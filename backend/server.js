// TRIVASTORE backend: keeps the Midtrans server key and RajaOngkir API key
// off the phone. The Flutter app only talks to these endpoints.
//
//   POST /api/payment/create         -> Midtrans Snap transaction (token + redirect_url)
//   GET  /api/payment/status/:id     -> Midtrans transaction status
//   POST /api/payment/notification   -> Midtrans HTTP notification (webhook)
//   GET  /payment/finish             -> Snap "finish" redirect target
//   GET  /api/shipping/destinations  -> RajaOngkir destination search
//   POST /api/shipping/cost          -> RajaOngkir domestic shipping cost
//   POST /api/shipping/track         -> RajaOngkir waybill tracking
//   POST /api/ai/chat                -> Gemini AI advisor

import 'dotenv/config';
import crypto from 'node:crypto';
import cors from 'cors';
import express from 'express';

const env = (name, fallback = '') => (process.env[name] ?? fallback).trim();

const PORT = Number(env('PORT', '3000'));
const PUBLIC_BASE_URL = env('PUBLIC_BASE_URL', `http://localhost:${PORT}`).replace(/\/$/, '');

const MIDTRANS_SERVER_KEY = env('MIDTRANS_SERVER_KEY');
const MIDTRANS_PRODUCTION = env('MIDTRANS_IS_PRODUCTION', 'false') === 'true';
const SNAP_URL = MIDTRANS_PRODUCTION
  ? 'https://app.midtrans.com/snap/v1/transactions'
  : 'https://app.sandbox.midtrans.com/snap/v1/transactions';
const MIDTRANS_API = MIDTRANS_PRODUCTION
  ? 'https://api.midtrans.com'
  : 'https://api.sandbox.midtrans.com';

const RAJAONGKIR_API_KEY = env('RAJAONGKIR_API_KEY');
const RAJAONGKIR_BASE = env('RAJAONGKIR_BASE_URL', 'https://rajaongkir.komerce.id/api/v1').replace(/\/$/, '');
const RAJAONGKIR_ORIGIN_ID = env('RAJAONGKIR_ORIGIN_ID');
const GEMINI_API_KEY = env('GEMINI_API_KEY');
const GEMINI_MODEL = env('GEMINI_MODEL', 'gemini-3.5-flash-lite');
const GEMINI_URL = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(GEMINI_MODEL)}:generateContent`;

const app = express();
app.use(cors());
app.use(express.json({ limit: '100kb' }));

class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

const asyncRoute = (fn) => (req, res, next) => fn(req, res, next).catch(next);

function requireConfig(value, name) {
  if (!value) throw new HttpError(500, `${name} belum diatur di backend/.env`);
}

const aiRateLimits = new Map();
const AI_RATE_LIMIT = 20;
const AI_RATE_WINDOW_MS = 60_000;

function enforceAiRateLimit(req) {
  const now = Date.now();
  const clientIp = req.ip || req.socket.remoteAddress || 'unknown';
  const current = aiRateLimits.get(clientIp);

  if (!current || now - current.startedAt >= AI_RATE_WINDOW_MS) {
    aiRateLimits.set(clientIp, { startedAt: now, count: 1 });
    return;
  }
  if (current.count >= AI_RATE_LIMIT) {
    throw new HttpError(429, 'Terlalu banyak permintaan AI. Coba lagi sebentar.');
  }
  current.count++;

  if (aiRateLimits.size > 10000) {
    for (const [ip, limit] of aiRateLimits) {
      if (now - limit.startedAt >= AI_RATE_WINDOW_MS) aiRateLimits.delete(ip);
    }
  }
}

function validateGeminiRequest(body) {
  const systemParts = body?.systemInstruction?.parts;
  const instruction = Array.isArray(systemParts)
    ? systemParts.map((part) => part?.text).filter((text) => typeof text === 'string').join('\n')
    : '';
  if (!instruction || instruction.length > 20000) {
    throw new HttpError(400, 'Instruksi AI tidak valid.');
  }

  const contents = body?.contents;
  if (!Array.isArray(contents) || contents.length < 1 || contents.length > 19) {
    throw new HttpError(400, 'Riwayat chat tidak valid.');
  }

  let totalTextLength = 0;
  const validatedContents = contents.map((content, index) => {
    const expectedRole = index % 2 === 0 ? 'user' : 'model';
    const parts = content?.parts;
    if (content?.role !== expectedRole || !Array.isArray(parts) || parts.length !== 1 ||
        typeof parts[0]?.text !== 'string' || !parts[0].text.trim() ||
        parts[0].text.length > 8000) {
      throw new HttpError(400, 'Isi pesan AI tidak valid.');
    }
    totalTextLength += parts[0].text.length;
    return { role: expectedRole, parts: [{ text: parts[0].text }] };
  });
  if (totalTextLength > 50000) {
    throw new HttpError(400, 'Riwayat chat terlalu panjang. Mulai percakapan baru.');
  }

  return {
    systemInstruction: { parts: [{ text: instruction }] },
    contents: validatedContents,
    generationConfig: { maxOutputTokens: 700, temperature: 0.7 },
  };
}

app.post('/api/ai/chat', asyncRoute(async (req, res) => {
  requireConfig(GEMINI_API_KEY, 'GEMINI_API_KEY');
  enforceAiRateLimit(req);
  const payload = validateGeminiRequest(req.body);

  const response = await fetch(GEMINI_URL, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'x-goog-api-key': GEMINI_API_KEY,
    },
    body: JSON.stringify(payload),
  });
  const data = await response.json().catch(() => ({}));
  if (!response.ok) {
    const message = data?.error?.message || `Gemini API gagal (${response.status}).`;
    const status = response.status === 429 ? 429 : response.status >= 500 ? 503 : 502;
    throw new HttpError(status, message);
  }
  res.json(data);
}));

// ------------------------------------------------------------------ Midtrans

function midtransAuthHeader() {
  return 'Basic ' + Buffer.from(`${MIDTRANS_SERVER_KEY}:`).toString('base64');
}

const ORDER_ID_RE = /^[A-Za-z0-9\-_.~]{1,50}$/;

app.post('/api/payment/create', asyncRoute(async (req, res) => {
  requireConfig(MIDTRANS_SERVER_KEY, 'MIDTRANS_SERVER_KEY');
  const { order_id: orderId, gross_amount: grossAmount, items, customer } = req.body ?? {};

  if (typeof orderId !== 'string' || !ORDER_ID_RE.test(orderId)) {
    throw new HttpError(400, 'order_id tidak valid.');
  }
  if (!Array.isArray(items) || items.length === 0 || items.length > 50) {
    throw new HttpError(400, 'items wajib diisi.');
  }

  const itemDetails = items.map((it) => {
    const price = Number(it?.price);
    const quantity = Number(it?.quantity);
    if (!Number.isInteger(price) || price < 0 || !Number.isInteger(quantity) || quantity < 1) {
      throw new HttpError(400, 'Harga atau jumlah item tidak valid.');
    }
    return {
      id: String(it.id ?? '').slice(0, 50),
      name: String(it.name ?? 'Item').slice(0, 50),
      price,
      quantity,
    };
  });

  // Midtrans rejects the request unless gross_amount equals the item sum.
  const sum = itemDetails.reduce((acc, it) => acc + it.price * it.quantity, 0);
  if (sum !== Number(grossAmount)) {
    throw new HttpError(400, 'gross_amount tidak sama dengan total item.');
  }
  // NOTE for production: prices here come from the app. Before going live,
  // look product prices up from your own database instead of trusting them.

  const payload = {
    transaction_details: { order_id: orderId, gross_amount: sum },
    item_details: itemDetails,
    customer_details: {
      first_name: String(customer?.first_name ?? '').slice(0, 50),
      email: String(customer?.email ?? '').slice(0, 100),
      phone: String(customer?.phone ?? '').slice(0, 20),
      shipping_address: {
        first_name: String(customer?.first_name ?? '').slice(0, 50),
        phone: String(customer?.phone ?? '').slice(0, 20),
        address: String(customer?.address ?? '').slice(0, 200),
        country_code: 'IDN',
      },
    },
    callbacks: { finish: `${PUBLIC_BASE_URL}/payment/finish` },
  };

  const response = await fetch(SNAP_URL, {
    method: 'POST',
    headers: {
      Accept: 'application/json',
      'Content-Type': 'application/json',
      Authorization: midtransAuthHeader(),
    },
    body: JSON.stringify(payload),
  });
  const data = await response.json().catch(() => ({}));
  if (!response.ok || !data.token) {
    const msg = Array.isArray(data.error_messages) ? data.error_messages.join(', ') : 'Gagal membuat transaksi Midtrans.';
    throw new HttpError(502, msg);
  }
  res.json({ token: data.token, redirect_url: data.redirect_url });
}));

app.get('/api/payment/status/:orderId', asyncRoute(async (req, res) => {
  requireConfig(MIDTRANS_SERVER_KEY, 'MIDTRANS_SERVER_KEY');
  const { orderId } = req.params;
  if (!ORDER_ID_RE.test(orderId)) throw new HttpError(400, 'order_id tidak valid.');

  const response = await fetch(`${MIDTRANS_API}/v2/${encodeURIComponent(orderId)}/status`, {
    headers: { Accept: 'application/json', Authorization: midtransAuthHeader() },
  });
  const data = await response.json().catch(() => ({}));

  // 404 = Snap page opened but no payment method chosen yet.
  if (data.status_code === '404') {
    return res.json({ order_id: orderId, transaction_status: 'pending' });
  }
  if (!response.ok || !data.transaction_status) {
    throw new HttpError(502, data.status_message || 'Gagal memeriksa status Midtrans.');
  }
  res.json({
    order_id: data.order_id,
    transaction_status: data.transaction_status,
    fraud_status: data.fraud_status ?? null,
    payment_type: data.payment_type ?? null,
    gross_amount: data.gross_amount,
  });
}));

// Configure this URL as "Payment Notification URL" in the Midtrans dashboard.
app.post('/api/payment/notification', asyncRoute(async (req, res) => {
  requireConfig(MIDTRANS_SERVER_KEY, 'MIDTRANS_SERVER_KEY');
  const { order_id: orderId, status_code: statusCode, gross_amount: grossAmount, signature_key: signature } = req.body ?? {};
  const expected = crypto
    .createHash('sha512')
    .update(`${orderId}${statusCode}${grossAmount}${MIDTRANS_SERVER_KEY}`)
    .digest('hex');
  if (typeof signature !== 'string' || signature.length !== expected.length ||
      !crypto.timingSafeEqual(Buffer.from(signature), Buffer.from(expected))) {
    throw new HttpError(403, 'Signature tidak valid.');
  }
  // Hook point: update the order in your database here.
  console.log(`[midtrans] ${orderId}: ${req.body.transaction_status} (${req.body.payment_type ?? '-'})`);
  res.json({ received: true });
}));

app.get('/payment/finish', (_req, res) => {
  res.type('html').send(`<!DOCTYPE html><html lang="id"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>TRIVASTORE</title>
<style>body{font-family:system-ui,sans-serif;background:#121212;color:#fff;display:grid;place-items:center;height:100vh;margin:0;text-align:center}
p{color:#aaa}</style></head><body><div><h2>Pembayaran selesai diproses</h2>
<p>Silakan kembali ke aplikasi TRIVASTORE untuk melihat status pesanan.</p></div></body></html>`);
});

// ---------------------------------------------------------------- RajaOngkir

async function rajaongkir(path, { method = 'GET', query, form } = {}) {
  requireConfig(RAJAONGKIR_API_KEY, 'RAJAONGKIR_API_KEY');
  const url = new URL(`${RAJAONGKIR_BASE}${path}`);
  for (const [k, v] of Object.entries(query ?? {})) url.searchParams.set(k, String(v));

  const response = await fetch(url, {
    method,
    headers: {
      key: RAJAONGKIR_API_KEY,
      Accept: 'application/json',
      ...(form ? { 'Content-Type': 'application/x-www-form-urlencoded' } : {}),
    },
    body: form ? new URLSearchParams(form).toString() : undefined,
  });
  const data = await response.json().catch(() => ({}));
  if (!response.ok) {
    const msg = data?.meta?.message || `RajaOngkir error (${response.status})`;
    throw new HttpError(response.status === 404 ? 404 : 502, msg);
  }
  return data?.data;
}

app.get('/api/shipping/destinations', asyncRoute(async (req, res) => {
  const search = String(req.query.search ?? '').trim();
  if (search.length < 3) return res.json({ data: [] });
  const data = await rajaongkir('/destination/domestic-destination', {
    query: { search, limit: 15, offset: 0 },
  });
  res.json({
    data: (Array.isArray(data) ? data : []).map((d) => ({ id: d.id, label: d.label })),
  });
}));

app.post('/api/shipping/cost', asyncRoute(async (req, res) => {
  requireConfig(RAJAONGKIR_ORIGIN_ID, 'RAJAONGKIR_ORIGIN_ID');
  const { destination, weight, courier } = req.body ?? {};
  const grams = Number(weight);
  if (!destination || !Number.isInteger(grams) || grams < 1 || grams > 50000) {
    throw new HttpError(400, 'destination dan weight (gram) wajib diisi.');
  }
  const data = await rajaongkir('/calculate/domestic-cost', {
    method: 'POST',
    form: {
      origin: RAJAONGKIR_ORIGIN_ID,
      destination: String(destination),
      weight: String(grams),
      courier: String(courier || 'jne:sicepat:jnt:pos:anteraja'),
      price: 'lowest',
    },
  });
  res.json({
    data: (Array.isArray(data) ? data : []).map((o) => ({
      courier_code: o.code,
      courier_name: o.name,
      service: o.service,
      description: o.description,
      cost: Number(o.cost) || 0,
      etd: o.etd || '-',
    })),
  });
}));

app.post('/api/shipping/track', asyncRoute(async (req, res) => {
  const awb = String(req.body?.awb ?? '').trim();
  const courier = String(req.body?.courier ?? '').trim().toLowerCase();
  if (!/^[A-Za-z0-9\-]{5,40}$/.test(awb) || !/^[a-z0-9]{2,20}$/.test(courier)) {
    throw new HttpError(400, 'Nomor resi atau kurir tidak valid.');
  }
  const query = { awb, courier };
  // JNE requires the last 5 digits of the receiver's phone number.
  if (req.body?.last_phone_number) query.last_phone_number = String(req.body.last_phone_number);

  const d = await rajaongkir('/track/waybill', { method: 'POST', query });
  if (!d) throw new HttpError(404, 'Data resi tidak ditemukan.');

  const summary = d.summary ?? {};
  const manifest = Array.isArray(d.manifest) ? d.manifest : [];
  const events = manifest
    .map((m) => ({
      description: m.manifest_description ?? '',
      date_time: [m.manifest_date, m.manifest_time].filter(Boolean).join(' '),
      location: m.city_name ?? '',
    }))
    .sort((a, b) => (a.date_time < b.date_time ? 1 : -1)); // newest first

  res.json({
    data: {
      awb: summary.waybill_number || awb.toUpperCase(),
      courier_name: summary.courier_name || courier.toUpperCase(),
      service: summary.service_code || '',
      status: d.delivery_status?.status || summary.status || '',
      delivered: Boolean(d.delivered),
      shipper: summary.shipper_name || '',
      receiver: summary.receiver_name || '',
      origin: summary.origin || '',
      destination: summary.destination || '',
      pod_receiver: d.delivery_status?.pod_receiver || null,
      events,
    },
  });
}));

// --------------------------------------------------------------------- misc

app.get('/health', (_req, res) => {
  res.json({
    ok: true,
    midtrans: MIDTRANS_SERVER_KEY ? (MIDTRANS_PRODUCTION ? 'production' : 'sandbox') : 'not configured',
    rajaongkir: RAJAONGKIR_API_KEY ? 'configured' : 'not configured',
    gemini: GEMINI_API_KEY ? 'configured' : 'not configured',
  });
});

app.use((err, _req, res, _next) => {
  const status = err instanceof HttpError ? err.status : 500;
  if (status >= 500) console.error(err);
  res.status(status).json({ message: err instanceof HttpError ? err.message : 'Terjadi kesalahan di server.' });
});

app.listen(PORT, () => {
  console.log(`TRIVASTORE backend on http://localhost:${PORT}`);
  console.log(`Midtrans: ${MIDTRANS_SERVER_KEY ? (MIDTRANS_PRODUCTION ? 'production' : 'sandbox') : 'NOT CONFIGURED'}`);
  console.log(`RajaOngkir: ${RAJAONGKIR_API_KEY ? 'configured' : 'NOT CONFIGURED'}`);
  console.log(`Gemini: ${GEMINI_API_KEY ? `configured (${GEMINI_MODEL})` : 'NOT CONFIGURED'}`);
});

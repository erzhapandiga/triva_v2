# TRIVASTORE backend (Midtrans + RajaOngkir)

```
Flutter app ──► backend (Node.js) ──► Midtrans / RajaOngkir / Gemini
```

Server key Midtrans, API key RajaOngkir, dan satu Gemini API key bersama
**hanya disimpan di backend**, tidak pernah di aplikasi.

## Menjalankan backend

```bash
cd backend
npm install
cp .env.example .env      # isi key Gemini (dan key layanan lain jika digunakan)
npm start                 # http://localhost:3000, cek http://localhost:3000/health
```

- **Midtrans**: ambil *Server Key* Sandbox di Dashboard > Settings > Access Keys. Atur *Payment Notification URL* ke `https://<domain-backend>/api/payment/notification`.
- **RajaOngkir**: ambil API key di dashboard Komerce. Isi `RAJAONGKIR_ORIGIN_ID` dengan ID kecamatan toko, yang bisa dicari lewat `GET /api/shipping/destinations?search=<nama daerah>`.
- **Gemini**: isi `GEMINI_API_KEY` dengan key Google AI Studio. Satu key ini dipakai server untuk semua pengguna; jangan masukkan ke aplikasi atau commit file `.env`.

## Menjalankan aplikasi Flutter dengan backend

```bash
flutter pub get
# Web di komputer yang sama:
flutter run -d chrome --dart-define=BACKEND_URL=http://localhost:3000
# Emulator Android (10.0.2.2 = localhost komputer):
flutter run --dart-define=BACKEND_URL=http://10.0.2.2:3000
# HP fisik: pakai IP LAN komputer atau tunnel HTTPS, dan samakan PUBLIC_BASE_URL di .env
```

Tanpa `BACKEND_URL`, AI Advisor memakai jawaban **Mode Demo**; ongkir, pembayaran, dan pelacakan juga disimulasikan. Endpoint AI dibatasi 20 permintaan per IP per menit.

Di Android/iOS, halaman Snap tampil di dalam aplikasi (WebView) dan tertutup otomatis saat Midtrans mengarahkan ke `/payment/finish`. Di web/desktop, halaman Snap dibuka di browser dan pengguna menekan "Saya Sudah Bayar, Cek Status".

## Endpoint

| Method | Path | Fungsi |
|---|---|---|
| POST | `/api/payment/create` | Membuat transaksi Snap, mengembalikan `token` dan `redirect_url` |
| GET | `/api/payment/status/:orderId` | Status transaksi dari Midtrans |
| POST | `/api/payment/notification` | Webhook Midtrans, dengan verifikasi `signature_key` |
| GET | `/api/shipping/destinations?search=` | Cari kecamatan tujuan (RajaOngkir) |
| POST | `/api/shipping/cost` | Ongkir per kurir (`destination`, `weight` dalam gram) |
| POST | `/api/shipping/track` | Lacak resi (`awb`, `courier`, opsional `last_phone_number` untuk JNE) |
| POST | `/api/ai/chat` | Proxy aman untuk Gemini; key hanya digunakan backend |

## Sebelum produksi

- Backend saat ini memakai harga yang dikirim aplikasi. Ambil harga dari database sendiri agar tidak bisa dimanipulasi.
- Simpan pesanan dan status webhook di database (titik sambungnya ada di handler `/api/payment/notification`).
- Gunakan HTTPS. Izin HTTP biasa (cleartext) hanya aktif di build debug Android.
- Set `MIDTRANS_IS_PRODUCTION=true` dan pakai server key produksi.

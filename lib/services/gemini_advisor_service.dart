import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../data/dummy_data.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';

class AdvisorReply {
  const AdvisorReply({
    required this.text,
    required this.recommendedProducts,
    required this.isLiveGemini,
    this.interactionId,
  });

  final String text;
  final List<IPhoneProduct> recommendedProducts;
  final bool isLiveGemini;
  final String? interactionId;
}

class GeminiAdvisorService {
  GeminiAdvisorService({http.Client? client, String? backendUrl})
    : _client = client ?? http.Client(),
      _backendUrl = backendUrl ?? AppConfig.backendUrl;

  static const int _maxRequestAttempts = 3;

  final http.Client _client;
  final String _backendUrl;
  final Map<String, List<Map<String, Object?>>> _sessions = {};

  String _buildCatalogSystemInstruction() {
    final buffer = StringBuffer()
      ..writeln(
        'Kamu adalah TRIVA AI Advisor, asisten ahli iPhone pre-owned tersertifikasi di aplikasi TRIVASTORE (Indonesia).',
      )
      ..writeln(
        'Tugasmu membantu pembeli memilih atau membandingkan iPhone second berkualitas dari katalog resmi TRIVASTORE di bawah ini.',
      )
      ..writeln(
        'Jawab dengan bahasa Indonesia yang ringkas, jujur, ramah, dan terstruktur (poin singkat).',
      )
      ..writeln(
        'Setiap kali merekomendasikan unit spesifik dari katalog, sertakan tag [REC:<product_id>] di akhir paragraf agar aplikasi menampilkan kartu produk interaktif (maksimal 3 tag).',
      )
      ..writeln(
        'Semua unit TRIVASTORE bergaransi 30 hari pengembalian, lulus 32 titik QC, 100% original Apple, pembayaran via Midtrans (VA, QRIS, e-wallet, kartu kredit), ongkir dihitung otomatis via RajaOngkir, dan resi bisa dilacak di menu Akun > Lacak Paket.',
      )
      ..writeln('\nKATALOG TRIVASTORE SAAT INI:');

    for (final p in DummyData.products) {
      buffer.writeln(
        '- id=${p.id} | ${p.name} | Harga=${formatRupiah(p.price)} | Grade=${p.grade} | Battery=${p.batteryHealth}% | Chip=${p.chipset} | Layar=${p.displaySize} | Kamera=${p.cameraSummary} | Catatan=${p.conditionNote}',
      );
    }
    return buffer.toString();
  }

  Future<AdvisorReply> askAdvisor({
    required String prompt,
    String? previousInteractionId,
  }) async {
    if (_backendUrl.trim().isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 550));
      return _buildOfflineDemoReply(prompt);
    }

    final sessionId =
        previousInteractionId != null &&
            _sessions.containsKey(previousInteractionId)
        ? previousInteractionId
        : 'triva_${DateTime.now().microsecondsSinceEpoch}';
    final history = <Map<String, Object?>>[
      ...?_sessions[sessionId],
      {
        'role': 'user',
        'parts': <Map<String, String>>[
          {'text': prompt},
        ],
      },
    ];
    if (history.length > 19) {
      history.removeRange(0, history.length - 19);
    }

    final payload = <String, dynamic>{
      'systemInstruction': {
        'parts': <Map<String, String>>[
          {'text': _buildCatalogSystemInstruction()},
        ],
      },
      'contents': history,
      'generationConfig': {'maxOutputTokens': 700, 'temperature': 0.7},
    };

    final baseUrl = _backendUrl.endsWith('/')
        ? _backendUrl.substring(0, _backendUrl.length - 1)
        : _backendUrl;
    final endpoint = Uri.parse('$baseUrl/api/ai/chat');
    final response = await _sendRequest(endpoint: endpoint, payload: payload);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_errorMessage(response));
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'Respons Gemini memiliki format yang tidak valid.',
      );
    }
    final data = decoded;
    final rawText = _extractTextFromResponse(data);
    if (rawText.isEmpty) {
      final blockReason = (data['promptFeedback'] as Map?)?['blockReason'];
      throw Exception(
        blockReason == null
            ? 'Gemini tidak mengembalikan jawaban teks. Coba ubah pertanyaanmu.'
            : 'Pertanyaan tidak dapat dijawab oleh Gemini ($blockReason).',
      );
    }

    _sessions[sessionId] = [
      ...history,
      {
        'role': 'model',
        'parts': <Map<String, String>>[
          {'text': rawText},
        ],
      },
    ];

    final recommendations = _extractRecommendations(rawText);
    final cleanedText = rawText
        .replaceAll(RegExp(r'\[REC:[^\]]+\]'), '')
        .trim();

    return AdvisorReply(
      text: cleanedText.isEmpty
          ? 'Maaf, belum ada respons teks dari Gemini.'
          : cleanedText,
      recommendedProducts: recommendations,
      isLiveGemini: true,
      interactionId: sessionId,
    );
  }

  Future<http.Response> _sendRequest({
    required Uri endpoint,
    required Map<String, dynamic> payload,
  }) async {
    for (var attempt = 1; attempt <= _maxRequestAttempts; attempt++) {
      try {
        final response = await _client
            .post(
              endpoint,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(payload),
            )
            .timeout(const Duration(seconds: 30));

        final canRetry =
            response.statusCode == 429 ||
            response.statusCode == 500 ||
            response.statusCode == 502 ||
            response.statusCode == 503 ||
            response.statusCode == 504;
        if (!canRetry || attempt == _maxRequestAttempts) return response;

        await Future<void>.delayed(Duration(milliseconds: 400 * attempt));
      } on http.ClientException catch (error) {
        if (attempt == _maxRequestAttempts) {
          throw Exception(
            'Tidak dapat terhubung ke backend AI: ${error.message}',
          );
        }
        await Future<void>.delayed(Duration(milliseconds: 400 * attempt));
      } on TimeoutException {
        if (attempt == _maxRequestAttempts) {
          throw Exception('Permintaan ke backend AI melewati batas waktu.');
        }
        await Future<void>.delayed(Duration(milliseconds: 400 * attempt));
      }
    }

    throw StateError('Gemini request ended without a response.');
  }

  String _errorMessage(http.Response response) {
    var message = 'Backend AI gagal (${response.statusCode}).';
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        if (decoded['message'] is String) {
          message = decoded['message'] as String;
          return message;
        }
        final error = decoded['error'];
        if (error is Map<String, dynamic> && error['message'] is String) {
          message = error['message'] as String;
        }
      }
    } on FormatException {
      // Keep the status-based message for non-JSON error responses.
    }
    return message;
  }

  String _extractTextFromResponse(Map<String, dynamic> data) {
    final candidates = data['candidates'];
    if (candidates is! List || candidates.isEmpty) return '';
    final first = candidates.first;
    if (first is! Map<String, dynamic>) return '';
    final content = first['content'];
    if (content is! Map<String, dynamic>) return '';
    final parts = content['parts'];
    if (parts is! List) return '';

    final buffer = StringBuffer();
    for (final part in parts) {
      if (part is Map<String, dynamic> && part['text'] is String) {
        if (buffer.isNotEmpty) buffer.writeln();
        buffer.write(part['text'] as String);
      }
    }
    return buffer.toString().trim();
  }

  List<IPhoneProduct> _extractRecommendations(String text) {
    final matches = RegExp(r'\[REC:([a-zA-Z0-9\-_]+)\]').allMatches(text);
    final found = <IPhoneProduct>[];
    final seenIds = <String>{};

    for (final m in matches) {
      final id = m.group(1);
      if (id == null || seenIds.contains(id)) continue;
      final product = DummyData.products.where((p) => p.id == id).firstOrNull;
      if (product != null) {
        found.add(product);
        seenIds.add(id);
      }
    }

    if (found.isEmpty) {
      final lower = text.toLowerCase();
      for (final p in DummyData.products) {
        if (lower.contains(p.series.toLowerCase()) && !seenIds.contains(p.id)) {
          found.add(p);
          seenIds.add(p.id);
          if (found.length >= 2) break;
        }
      }
    }
    return found.take(3).toList();
  }

  AdvisorReply _buildOfflineDemoReply(String prompt) {
    final q = prompt.toLowerCase();

    if (q.contains('lacak') ||
        q.contains('resi') ||
        q.contains('kirim') ||
        q.contains('paket')) {
      return const AdvisorReply(
        text:
            'Cara melacak paket di TRIVASTORE:\n'
            '• Buka tab Akun > Pesanan Saya, lalu tekan tombol "Lacak" pada pesanan yang sudah dikirim.\n'
            '• Atau buka Akun > Lacak Paket, pilih kurir (JNE, SiCepat, J&T, dll.) dan masukkan nomor resi.\n'
            '• Riwayat perjalanan paket diambil langsung dari RajaOngkir.\n\n'
            'Nomor resi muncul setelah unit lolos QC dan diserahkan ke kurir (biasanya 1x24 jam setelah pembayaran).',
        recommendedProducts: [],
        isLiveGemini: false,
      );
    }

    if (q.contains('bayar') ||
        q.contains('pembayaran') ||
        q.contains('midtrans') ||
        q.contains('ongkir') ||
        q.contains('qris')) {
      return const AdvisorReply(
        text:
            'Pembayaran di TRIVASTORE diproses aman oleh Midtrans:\n'
            '• Virtual Account (BCA, BNI, BRI, Mandiri, Permata)\n'
            '• QRIS, GoPay & ShopeePay\n'
            '• Kartu kredit/debit dan gerai Indomaret/Alfamart\n\n'
            'Ongkos kirim dihitung otomatis lewat RajaOngkir saat checkout berdasarkan kecamatan tujuan dan berat paket. Kamu bisa pilih kurir termurah atau tercepat.',
        recommendedProducts: [],
        isLiveGemini: false,
      );
    }

    if (q.contains('7') ||
        q.contains('6') ||
        q.contains('budget') ||
        q.contains('murah')) {
      final p13 = DummyData.products.firstWhere((p) => p.id == 'ip13-128-mid');
      final p13Pro = DummyData.products.firstWhere(
        (p) => p.id == 'ip13pro-128-blk',
      );
      final p14 = DummyData.products.firstWhere((p) => p.id == 'ip14-128-slv');
      return AdvisorReply(
        text:
            'Untuk budget Rp 5–7 jutaan di TRIVASTORE, ini 3 opsi paling worth it:\n'
            '• iPhone 13 128GB (${formatRupiah(p13.price)}) — Battery 89%, paling hemat untuk harian.\n'
            '• iPhone 13 Pro 128GB (${formatRupiah(p13Pro.price)}) — Layar 120Hz ProMotion + Triple Camera Grade A.\n'
            '• iPhone 14 128GB (${formatRupiah(p14.price)}) — Photonic Engine & usia dukungan iOS lebih panjang.\n\n'
            'Tips: Masukkan Gemini API Key lewat ikon kunci di kanan atas untuk konsultasi interaktif real-time dengan Gemini 3.5 Flash Lite.',
        recommendedProducts: [p13Pro, p14, p13],
        isLiveGemini: false,
      );
    }

    if (q.contains('kamera') ||
        q.contains('foto') ||
        q.contains('pro') ||
        q.contains('baterai')) {
      final p15Pro = DummyData.products.firstWhere(
        (p) => p.id == 'ip15pro-256-nat',
      );
      final p14Pro = DummyData.products.firstWhere(
        (p) => p.id == 'ip14pro-256-prp',
      );
      return AdvisorReply(
        text:
            'Kalau prioritasmu kamera Pro & baterai awet:\n'
            '• iPhone 15 Pro 256GB (${formatRupiah(p15Pro.price)}) — Battery Health 96%, bodi Titanium ringan, chip A17 Pro & video Log.\n'
            '• iPhone 14 Pro 256GB (${formatRupiah(p14Pro.price)}) — Battery Health 91%, kamera utama 48MP ProRAW + Dynamic Island.',
        recommendedProducts: [p15Pro, p14Pro],
        isLiveGemini: false,
      );
    }

    if (q.contains('16') || q.contains('baru') || q.contains('terbaru')) {
      final p16 = DummyData.products.firstWhere((p) => p.id == 'ip16-128-ult');
      final p15 = DummyData.products.firstWhere((p) => p.id == 'ip15-128-blk');
      return AdvisorReply(
        text:
            'Untuk seri terbaru dengan kondisi like-new:\n'
            '• iPhone 16 Basic 128GB Ultramarine (${formatRupiah(p16.price)}) — Battery Health 99%, chip A18 siap Apple Intelligence & Camera Control.\n'
            '• iPhone 15 128GB Black (${formatRupiah(p15.price)}) — Battery Health 95%, sudah USB-C & Dynamic Island dengan harga lebih hemat.',
        recommendedProducts: [p16, p15],
        isLiveGemini: false,
      );
    }

    final p13Pro = DummyData.products.firstWhere(
      (p) => p.id == 'ip13pro-128-blk',
    );
    final p14 = DummyData.products.firstWhere((p) => p.id == 'ip14-128-slv');
    return AdvisorReply(
      text:
          'Halo! Saya TRIVA AI Advisor. Berdasarkan stok Grade A terlaris saat ini:\n'
          '• iPhone 13 Pro 128GB Black (${formatRupiah(p13Pro.price)}) — Favorit dengan layar 120Hz ProMotion.\n'
          '• iPhone 14 128GB Silver (${formatRupiah(p14.price)}) — Desain modern dengan Battery Health 87%.\n\n'
          'Ceritakan budget atau kebutuhanmu (kamera, gaming, atau baterai), atau tap ikon kunci di kanan atas untuk mengaktifkan Live Gemini API.',
      recommendedProducts: [p13Pro, p14],
      isLiveGemini: false,
    );
  }
}

import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class BackendException implements Exception {
  BackendException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Thin JSON client for the TRIVASTORE backend (see /backend). The backend
/// holds the Midtrans server key and RajaOngkir API key; the app never does.
class BackendClient {
  BackendClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 20);

  Future<Map<String, dynamic>> get(
    String path, [
    Map<String, String>? query,
  ]) async {
    return _send(() => _client.get(AppConfig.endpoint(path, query)));
  }

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    return _send(
      () => _client.post(
        AppConfig.endpoint(path),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );
  }

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    final http.Response response;
    try {
      response = await request().timeout(_timeout);
    } on TimeoutException {
      throw BackendException('Server tidak merespons. Coba lagi sebentar.');
    } catch (_) {
      throw BackendException(
        'Tidak bisa terhubung ke server TRIVASTORE (${AppConfig.backendUrl}).',
      );
    }

    Map<String, dynamic> json;
    try {
      json = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw BackendException('Respons server tidak valid (${response.statusCode}).');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw BackendException(
        '${json['message'] ?? 'Permintaan gagal (${response.statusCode}).'}',
      );
    }
    return json;
  }
}

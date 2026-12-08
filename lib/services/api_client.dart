import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'api_config.dart';

/// Kesalahan dari server atau jaringan. statusCode 0 = tidak bisa terhubung.
class ApiException implements Exception {
  ApiException(this.statusCode, this.message, {this.errors = const {}});

  final int statusCode;
  final String message;
  final Map<String, dynamic> errors;

  bool get isNetwork => statusCode == 0;
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Klien HTTP sederhana (hanya memakai dart:io, tanpa paket tambahan).
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  final HttpClient _http = HttpClient()
    ..connectionTimeout = const Duration(seconds: 10);

  /// Token aktif untuk permintaan HTTP; ApiStore menyimpan sesi secara aman.
  String? token;

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<dynamic> post(String path, [Object? body]) =>
      _send('POST', path, body: body);

  Future<dynamic> put(String path, [Object? body]) =>
      _send('PUT', path, body: body);

  Future<dynamic> patch(String path, [Object? body]) =>
      _send('PATCH', path, body: body);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
  }) async {
    final base = Uri.parse('${ApiConfig.baseUrl}$path');
    final uri = (query == null || query.isEmpty)
        ? base
        : base.replace(queryParameters: query);

    try {
      return await _request(method, uri, body).timeout(
        const Duration(seconds: 20),
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(
        0,
        'Server tidak merespons. Pastikan backend berjalan lalu coba lagi.',
      );
    } on SocketException {
      throw ApiException(
        0,
        'Tidak dapat terhubung ke server. Periksa koneksi dan alamat API.',
      );
    } on HttpException {
      throw ApiException(0, 'Koneksi ke server terputus. Silakan coba lagi.');
    } on HandshakeException {
      throw ApiException(0, 'Koneksi aman ke server gagal.');
    }
  }

  Future<dynamic> _request(String method, Uri uri, Object? body) async {
    final request = await _http.openUrl(method, uri);
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final current = token;
    if (current != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $current');
    }
    if (body != null) {
      final bytes = utf8.encode(jsonEncode(body));
      request.headers.set(
        HttpHeaders.contentTypeHeader,
        'application/json; charset=utf-8',
      );
      request.contentLength = bytes.length;
      request.add(bytes);
    }

    final response = await request.close();
    final text = await response.transform(utf8.decoder).join();

    dynamic decoded;
    if (text.isNotEmpty) {
      try {
        decoded = jsonDecode(text);
      } catch (_) {
        decoded = null;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    var message = 'Terjadi kesalahan pada server (${response.statusCode}).';
    var errors = <String, dynamic>{};
    if (decoded is Map) {
      final m = decoded['message'];
      if (m is String && m.isNotEmpty) message = m;
      final e = decoded['errors'];
      if (e is Map) errors = Map<String, dynamic>.from(e);
    }
    throw ApiException(response.statusCode, message, errors: errors);
  }
}

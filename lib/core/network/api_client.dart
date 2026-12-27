import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int status;
  final String code;
  const ApiException(this.message, {this.status = 0, this.code = ''});

  @override
  String toString() => message;
}

String _alamatBawaan() {
  const dariBuild = String.fromEnvironment('API_BASE_URL');
  if (dariBuild.isNotEmpty) return dariBuild;
  return 'https://sewaskill-kelompok-1.vercel.app/api/v1';
}

class ApiClient {
  static final instance = ApiClient._();

  ApiClient._();

  final String baseUrl = _alamatBawaan();

  String? _token;

  bool get punyaToken => _token != null;

  void simpanToken(String? token) => _token = token;

  Future<({String token, String? cookie})> _ambilCsrf(
    http.Client client,
  ) async {
    final uri = Uri.parse('$baseUrl/auth/csrf');
    final response = await client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        'Gagal memulai sesi ke server (${response.statusCode}).',
        status: response.statusCode,
        code: 'CSRF_INIT_FAILED',
      );
    }
    final payload = jsonDecode(utf8.decode(response.bodyBytes));
    final data = payload is Map ? payload['data'] : null;
    final csrfToken = data is Map ? data['token'] : null;
    if (csrfToken is! String || csrfToken.isEmpty) {
      throw const ApiException(
        'Token CSRF tidak valid.',
        code: 'INVALID_RESPONSE',
      );
    }
    final setCookie = response.headers['set-cookie'];
    String? sidCookie;
    if (setCookie != null) {
      final match = RegExp(r'sewaskill\.sid=([^;\s,]+)').firstMatch(setCookie);
      if (match != null) {
        sidCookie = 'sewaskill.sid=${match.group(1)}';
      }
    }
    return (token: csrfToken, cookie: sidCookie);
  }

  Future<dynamic> request(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
  }) async {
    var uri = Uri.parse(baseUrl + path);
    if (query != null && query.isNotEmpty) {
      uri = uri.replace(queryParameters: query);
    }
    final headers = <String, String>{
      'Accept': 'application/json',
      'X-Auth-Mode': 'bearer',
    };
    if (_token != null) headers['Authorization'] = 'Bearer $_token';
    if (body != null) headers['Content-Type'] = 'application/json';
    final encoded = body == null ? null : jsonEncode(body);
    http.Response response;
    try {
      final client = http.Client();
      try {
        final isMutation = !const ['GET', 'HEAD', 'OPTIONS'].contains(method);
        if (_token == null && isMutation && path != '/auth/csrf') {
          final csrf = await _ambilCsrf(client);
          headers['X-CSRF-Token'] = csrf.token;
          if (csrf.cookie != null) headers['Cookie'] = csrf.cookie!;
        }
        final req = http.Request(method, uri)..headers.addAll(headers);
        if (encoded != null) req.body = encoded;
        response = await http.Response.fromStream(
          await client.send(req).timeout(const Duration(seconds: 25)),
        );
      } finally {
        client.close();
      }
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Server tidak merespons. Coba lagi sebentar.',
        code: 'TIMEOUT',
      );
    } catch (_) {
      throw const ApiException(
        'API tidak dapat dihubungi. Periksa koneksi internet atau alamat server.',
        code: 'NETWORK_ERROR',
      );
    }
    if (response.statusCode == 204) return null;
    dynamic payload;
    try {
      payload = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      payload = null;
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      var pesan = 'API gagal merespons (${response.statusCode}).';
      var kode = '';
      if (payload is Map && payload['error'] is Map) {
        final error = payload['error'] as Map;
        kode = '${error['code'] ?? ''}';
        if (error['message'] is String) pesan = error['message'];
        if (error['fields'] is List && (error['fields'] as List).isNotEmpty) {
          pesan = (error['fields'] as List).join(' ');
        }
      }
      if (response.statusCode == 401 && kode != 'INVALID_CREDENTIALS') {
        _token = null;
      }
      throw ApiException(pesan, status: response.statusCode, code: kode);
    }
    if (payload is! Map || !payload.containsKey('data')) {
      throw const ApiException(
        'Respons API tidak valid.',
        code: 'INVALID_RESPONSE',
      );
    }
    return payload;
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) async =>
      (await request('GET', path, query: query))['data'];

  Future<dynamic> post(String path, [Object? body]) async =>
      (await request('POST', path, body: body ?? const {}))?['data'];

  Future<dynamic> patch(String path, Object body) async =>
      (await request('PATCH', path, body: body))?['data'];

  Future<dynamic> put(String path, [Object? body]) async =>
      (await request('PUT', path, body: body))?['data'];

  Future<void> delete(String path, {Object? body}) async {
    await request('DELETE', path, body: body);
  }

  Future<List<Map<String, dynamic>>> daftar(
    String path, {
    Map<String, String> query = const {},
  }) async {
    final baris = <Map<String, dynamic>>[];
    var halaman = 1;
    while (true) {
      final hasil = await request(
        'GET',
        path,
        query: {...query, 'page': '$halaman', 'pageSize': '100'},
      );
      final data = (hasil['data'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      baris.addAll(data);
      final total = (hasil['meta']?['total'] as num?)?.toInt() ?? baris.length;
      if (baris.length >= total || data.isEmpty) return baris;
      halaman++;
    }
  }
}

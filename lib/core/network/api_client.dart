import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import 'http_client_stub.dart'
    if (dart.library.js_interop) 'http_client_web.dart';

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

// Field names in the server's validation messages, as shown in the forms.
const _namaKolom = {
  'name': 'nama',
  'email': 'email',
  'password': 'kata sandi',
  'location': 'provinsi',
  'skills': 'keahlian',
  'experience': 'pengalaman',
  'title': 'nama jasa',
  'category': 'kategori',
  'description': 'deskripsi',
  'days': 'lama pengerjaan',
  'portfolioUrl': 'link portfolio',
  'packages': 'pilihan layanan',
  'price': 'harga',
  'brief': 'brief',
  'buyerName': 'nama lengkap',
  'whatsapp': 'nomor WhatsApp',
  'comment': 'komentar',
  'rating': 'bintang',
  'resultUrl': 'hasil pekerjaan',
  'complaint': 'alasan komplain',
};

/// Turns messages such as "packages.0.price must not be greater than 1" into
/// one Indonesian sentence.
String pesanValidasi(List fields) {
  final kolom = <String>{};
  for (final field in fields) {
    final path = '$field'.split(' ').first.split('.');
    final nama = path.reversed
        .map((bagian) => _namaKolom[bagian])
        .whereType<String>()
        .firstOrNull;
    if (nama == null) return 'Periksa lagi data yang diisi.';
    kolom.add(nama);
  }
  return 'Periksa lagi isian ${kolom.join(', ')}.';
}

class ApiClient {
  static final instance = ApiClient._();

  ApiClient._();

  final String baseUrl = _alamatBawaan();

  // The server can sleep when unused and needs about a minute to start again.
  static const batasWaktu = Duration(seconds: 70);

  /// Called when the server no longer accepts the current token.
  void Function()? onSesiBerakhir;

  /// Goes up around every write, so a slow read can tell that it is outdated.
  int mutasi = 0;

  String? _token;

  bool get punyaToken => _token != null;

  void simpanToken(String? token) => _token = token;

  /// Wakes the server early. The result does not matter.
  Future<void> bangunkanServer() async {
    final client = buatClient();
    try {
      await client.get(Uri.parse('$baseUrl/health')).timeout(batasWaktu);
    } catch (_) {
      // The next real request reports connection problems.
    } finally {
      client.close();
    }
  }

  Future<({String token, String? cookie})>? _csrfBerjalan;

  /// In a browser all requests share one session, so writes that start at the
  /// same time must also share one CSRF request.
  Future<({String token, String? cookie})> _csrfBersama(http.Client client) =>
      _csrfBerjalan ??= _ambilCsrf(client)
          .whenComplete(() => _csrfBerjalan = null);

  Future<({String token, String? cookie})> _ambilCsrf(
    http.Client client,
  ) async {
    final uri = Uri.parse('$baseUrl/auth/csrf');
    final response = await client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(batasWaktu);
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
    http.MultipartFile? file,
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
    final token = _token;
    if (token != null) headers['Authorization'] = 'Bearer $token';
    if (body != null) headers['Content-Type'] = 'application/json';
    final encoded = body == null ? null : jsonEncode(body);
    final isMutation = !const ['GET', 'HEAD', 'OPTIONS'].contains(method);
    // Recording a view does not make loaded orders or services outdated.
    final mengubahData = isMutation && !path.startsWith('/users/me/recent');
    http.Response response;
    if (mengubahData) mutasi++;
    try {
      final client = buatClient();
      try {
        // Browsers also send the login cookie, which always needs a CSRF token.
        if (isMutation && (token == null || kIsWeb)) {
          final csrf = await (kIsWeb
              ? _csrfBersama(client)
              : _ambilCsrf(client));
          headers['X-CSRF-Token'] = csrf.token;
          if (csrf.cookie != null) headers['Cookie'] = csrf.cookie!;
        }
        final http.BaseRequest req;
        if (file != null) {
          req = http.MultipartRequest(method, uri)..files.add(file);
        } else {
          final jsonRequest = http.Request(method, uri);
          if (encoded != null) jsonRequest.body = encoded;
          req = jsonRequest;
        }
        req.headers.addAll(headers);
        // The limit covers the whole answer, not only its headers.
        response = await client
            .send(req)
            .then(http.Response.fromStream)
            .timeout(batasWaktu);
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
    } finally {
      if (mengubahData) mutasi++;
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
          pesan = pesanValidasi(error['fields'] as List);
        }
      }
      if (response.statusCode == 401 && kode != 'INVALID_CREDENTIALS') {
        pesan = 'Sesi berakhir. Silakan masuk lagi.';
        // An old response must not end a newer session.
        if (token != null && token == _token) {
          _token = null;
          onSesiBerakhir?.call();
        }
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

  Future<String> uploadCover(
    List<int> bytes,
    String filename,
    String type,
  ) async {
    final file = http.MultipartFile.fromBytes(
      'file',
      bytes,
      filename: filename,
      contentType: http.MediaType('image', type),
    );
    final result = await request('POST', '/media/images', file: file);
    final data = result['data'];
    final url = data is Map ? data['url'] : null;
    if (url is! String || url.isEmpty) {
      throw const ApiException('Alamat gambar tidak valid.');
    }
    return url;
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

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tubes_ppb_kelompok_1/core/network/api_client.dart';

void main() {
  test(
    'upload sends an authenticated multipart image and returns its URL',
    () async {
      final api = ApiClient.instance;
      api.simpanToken('test-token');
      addTearDown(() => api.simpanToken(null));

      final url = await http.runWithClient(
        () => api.uploadCover([1, 2, 3], 'cover.png', 'png'),
        () => MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, endsWith('/media/images'));
          expect(request.headers['authorization'], 'Bearer test-token');
          expect(
            request.headers['content-type'],
            startsWith('multipart/form-data;'),
          );
          expect(request.body, contains('name="file"; filename="cover.png"'));
          expect(request.body, contains('content-type: image/png'));
          expect(request.bodyBytes, containsAllInOrder([1, 2, 3]));
          return http.Response(
            jsonEncode({
              'data': {'url': '/uploads/cover.webp'},
            }),
            201,
          );
        }),
      );

      expect(url, '/uploads/cover.webp');
    },
  );
}

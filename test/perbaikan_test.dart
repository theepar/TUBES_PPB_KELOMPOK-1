import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tubes_ppb_kelompok_1/app/app.dart';
import 'package:tubes_ppb_kelompok_1/core/data/demo_store.dart';
import 'package:tubes_ppb_kelompok_1/core/network/api_client.dart';
import 'package:tubes_ppb_kelompok_1/core/utils/validators.dart';
import 'package:tubes_ppb_kelompok_1/core/widgets/ui_kit.dart';
import 'package:tubes_ppb_kelompok_1/features/order/widgets/order_detail_sheet.dart';

Map<String, Object?> _pesanan(
  String id, {
  String buyer = 'user',
  String seller = 'other',
  String status = 'menunggu_pembayaran',
  String hasil = '',
}) => {
  'id': id,
  'serviceId': 's1',
  'serviceTitle': 'Pesanan $id',
  'buyerId': buyer,
  'sellerId': seller,
  'buyer': {'id': buyer, 'name': 'Nama $buyer'},
  'seller': {'id': seller, 'name': 'Nama $seller'},
  'packageName': 'Dasar',
  'price': 10000,
  'status': status,
  'resultUrl': hasil,
  'createdAt': '2026-12-01T03:00:00.000Z',
};

/// A small stand-in for the server that keeps the requests it received.
class _Server {
  _Server(this.role);
  final String role;
  List<Map<String, Object?>> pembelian = [], masuk = [], ulasan = [];
  List<Map<String, Object?>> akun = [];
  bool sesiAktif = true;
  (int, String)? tolakSimpan;
  final permintaan = <String>[];
  final isi = <Object?>[];

  static const _jasa = {
    'id': 's1',
    'ownerId': 'other',
    'title': 'Logo Uji',
    'category': 'desain',
    'description': 'Deskripsi jasa untuk tes.',
    'days': 9,
    'location': 'Bali',
    'owner': {'id': 'other', 'name': 'Penjual Lain'},
    'available': true,
    'packages': [
      {'id': 'p1', 'name': 'Dasar', 'price': 10000},
    ],
  };

  Map<String, Object?> get _user => {
    'id': 'user',
    'role': role,
    'name': 'Test User',
    'email': 'user@example.com',
    'location': 'Bali',
    'balance': 50000,
  };

  late final client = MockClient((request) async {
    final path = request.url.path.split('/api/v1').last;
    final baca = request.method == 'GET';
    if (!baca) {
      permintaan.add('${request.method} $path');
      isi.add(request.body.isEmpty ? null : jsonDecode(request.body));
    }
    http.Response jawab(Object? data, [int status = 200]) =>
        http.Response(jsonEncode(data), status);
    if (path == '/auth/csrf')
      return jawab({
        'data': {'token': 'csrf'},
      });
    if (path == '/auth/login')
      return jawab({
        'data': {..._user, 'token': 't'},
      });
    if (!sesiAktif) {
      return jawab({
        'error': {'code': 'UNAUTHENTICATED', 'message': 'x'},
      }, 401);
    }
    final tolak = tolakSimpan;
    if (!baca && tolak != null) {
      return jawab({
        'error': {'code': 'X', 'message': tolak.$2},
      }, tolak.$1);
    }
    final data = switch (path) {
      '/auth/me' => _user,
      '/services' || '/admin/services' => [_jasa],
      '/services/s1' => _jasa,
      '/services/s1/reviews' => ulasan,
      '/orders' =>
        request.url.queryParameters['view'] == 'incoming' ? masuk : pembelian,
      '/admin/orders' => pembelian,
      '/admin/users' => akun,
      '/orders/a/delivery' => _pesanan('a', status: 'dikirim'),
      '/payments/config' => {'demoEnabled': true},
      '/dashboard/provider' => {
        'revenue': 0,
        'purchaseCount': 0,
        'rating': 0,
        'reviewCount': 0,
      },
      _ => baca ? <Object>[] : <String, Object?>{},
    };
    return jawab({'data': data});
  });
}

/// Logs in and opens the app with every request going to [server].
void _tes(
  String nama,
  _Server Function() buat,
  Future<void> Function(WidgetTester tester, _Server server) isi,
) => testWidgets(nama, (tester) async {
  final server = buat();
  await http.runWithClient(() async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await DemoStore.instance.login('user@example.com', 'rahasia');
    await tester.pumpWidget(const SewaSkillApp());
    await tester.pumpAndSettle();
    await isi(tester, server);
    await tester.pumpWidget(const SizedBox());
    await DemoStore.instance.logout();
  }, () => server.client);
});

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  _tes('Pulling down shows a new order', () => _Server('penyedia'), (
    tester,
    server,
  ) async {
    await _tap(tester, find.text('Riwayat'));
    expect(find.text('Pesanan baru'), findsNothing);
    server.masuk = [_pesanan('baru', buyer: 'other', seller: 'user')];
    await tester.fling(
      find.text('Pesanan masuk untuk jasamu.'),
      const Offset(0, 400),
      1200,
    );
    await tester.pumpAndSettle();
    expect(find.text('Pesanan baru'), findsOneWidget);
  });

  _tes(
    'A provider still sees earlier purchases',
    () {
      return _Server('penyedia')
        ..pembelian = [_pesanan('lama', status: 'dikirim')]
        ..masuk = [_pesanan('masuk', buyer: 'other', seller: 'user')];
    },
    (tester, server) async {
      await _tap(tester, find.text('Riwayat'));
      expect(find.text('Pesanan lama'), findsNothing);
      await _tap(tester, find.text('Pembelian saya'));
      expect(
        find.text('Pesanan masuk'),
        findsOneWidget,
        reason: 'only the pill',
      );
      await _tap(tester, find.text('Pesanan lama'));
      expect(find.text('Pekerjaan diterima'), findsOneWidget);
    },
  );

  _tes(
    'Errors are visible above the order sheet',
    () {
      return _Server('pencari')..pembelian = [_pesanan('a')];
    },
    (tester, server) async {
      await _tap(tester, find.text('Riwayat'));
      await _tap(tester, find.text('Pesanan a'));
      server.tolakSimpan = (409, 'Pesanan sudah berubah.');
      await _tap(tester, find.text('Batalkan pesanan'));
      await _tap(tester, find.text('Lanjutkan'));
      final pesan = find.text('Pesanan sudah berubah.');
      expect(pesan, findsOneWidget);
      // A SnackBar would sit inside the page, behind the sheet.
      expect(
        find.ancestor(of: pesan, matching: find.byType(Scaffold)),
        findsNothing,
      );
      expect(find.text('Detail pesanan'), findsOneWidget);
    },
  );

  _tes(
    'The delivered link can be opened and copied',
    () {
      return _Server('pencari')
        ..pembelian = [
          _pesanan(
            'a',
            status: 'dikirim',
            hasil: '- Link: https://example.com/x',
          ),
        ];
    },
    (tester, server) async {
      await _tap(tester, find.text('Riwayat'));
      await _tap(tester, find.text('Pesanan a'));
      await tester.scrollUntilVisible(
        find.text('Salin link'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Buka hasil'), findsOneWidget);
    },
  );

  _tes(
    'A revoked session returns to the login page',
    () {
      return _Server('pencari');
    },
    (tester, server) async {
      await _tap(tester, find.text('Profil'));
      await _tap(tester, find.text('Daftar jadi penyedia'));
      server.sesiAktif = false;
      await DemoStore.instance.segarkan().catchError((_) {});
      await tester.pumpAndSettle();
      expect(find.text('Coba akun demo'), findsOneWidget);
      expect(find.text('Sesi berakhir. Silakan masuk lagi.'), findsOneWidget);
    },
  );

  _tes(
    'An existing review is edited instead of added again',
    () {
      return _Server('pencari')
        ..ulasan = [
          {
            'id': 'r1',
            'serviceId': 's1',
            'userId': 'user',
            'rating': 4,
            'comment': 'Komentar lama',
          },
        ];
    },
    (tester, server) async {
      await _tap(tester, find.text('Logo Uji'));
      expect(find.textContaining('9 hari kerja'), findsOneWidget);
      expect(find.text('Tulis ulasan'), findsNothing);
      await _tap(tester, find.text('Ubah ulasan'));
      server.permintaan.clear();
      await tester.tap(find.text('Simpan ulasan'));
      await tester.tap(find.text('Simpan ulasan'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(server.permintaan, ['PATCH /reviews/r1']);
    },
  );

  _tes(
    'Admin does not see deleted accounts from old orders',
    () {
      return _Server('admin')
        ..pembelian = [_pesanan('a', buyer: 'hapus')]
        ..akun = [
          {'id': 'other', 'name': 'Penjual Lain', 'role': 'penyedia'},
        ];
    },
    (tester, server) async {
      final store = DemoStore.instance;
      expect(store.users.map((u) => u.id), ['other', 'user']);
      expect(store.namaUser('hapus'), 'Nama hapus');
    },
  );

  _tes(
    'A note with a colon is sent as plain text',
    () {
      return _Server('penyedia')
        ..masuk = [
          _pesanan('a', buyer: 'other', seller: 'user', status: 'dibayar'),
        ];
    },
    (tester, server) async {
      final store = DemoStore.instance;
      Future<void> kirim(String teks) async {
        final order = store.orders.single..status = 'dibayar';
        await store.kirimHasil(order, teks);
      }

      await kirim('Link: https://example.com/a');
      expect(server.isi.last, {'resultUrl': '- Link: https://example.com/a'});
      await kirim('https://example.com/a');
      expect(server.isi.last, {'resultUrl': 'https://example.com/a'});
    },
  );

  _tes(
    'An action that ends at once does not leave the app blocked',
    () {
      return _Server('pencari')..pembelian = [_pesanan('a')];
    },
    (tester, server) async {
      await _tap(tester, find.text('Riwayat'));
      await _tap(tester, find.text('Pesanan a'));
      await _tap(tester, find.text('Batalkan pesanan'));
      // Another device paid the order while the question was open.
      DemoStore.instance.orders.single.status = 'dibayar';
      await _tap(tester, find.text('Lanjutkan'));
      await tester.pump(const Duration(seconds: 6));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      expect(find.text('Detail pesanan'), findsNothing);
    },
  );

  _tes(
    'Session end on the payment page shows the login page',
    () {
      return _Server('pencari')..pembelian = [_pesanan('a')];
    },
    (tester, server) async {
      await _tap(tester, find.text('Riwayat'));
      await _tap(tester, find.text('Pesanan a'));
      await _tap(tester, find.text('Bayar sekarang'));
      server.sesiAktif = false;
      await _tap(tester, find.text('Bayar sekarang'));
      expect(find.text('Coba akun demo'), findsOneWidget);
      expect(find.text('Sesi berakhir. Silakan masuk lagi.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
      expect(find.text('Sesi berakhir. Silakan masuk lagi.'), findsNothing);
    },
  );

  _tes(
    'A reload that overlaps a write is loaded again',
    () {
      return _Server('pencari')..pembelian = [_pesanan('a')];
    },
    (tester, server) async {
      final store = DemoStore.instance;
      final reload = store.segarkan();
      final simpan = store.toggleFavorit('s1');
      server.pembelian = [_pesanan('a'), _pesanan('b')];
      await Future.wait([reload, simpan]);
      expect(store.orders.map((o) => o.id), ['a', 'b']);
    },
  );

  _tes(
    'A late answer from the previous account is ignored',
    () {
      return _Server('pencari');
    },
    (tester, server) async {
      final store = DemoStore.instance;
      final lama = store.segarkan().catchError((_) {});
      await store.logout();
      await lama;
      expect(store.pengguna, isNull);
      expect(store.orders, isEmpty);
    },
  );

  test('Punctuation after a link is not part of it', () {
    expect(
      urlPertama('Hasil: https://a.id/f/view, sandi 12'),
      'https://a.id/f/view',
    );
    expect(urlPertama('(https://a.id/x.zip).'), 'https://a.id/x.zip');
    expect(urlPertama('https://a.id/x_(1)'), 'https://a.id/x_(1)');
    expect(urlPertama('Link: Https://a.id/x'), 'Https://a.id/x');
    expect(urlPertama('tanpa link'), isNull);
  });

  test('Server validation messages are shown in Indonesian', () {
    expect(
      pesanValidasi([
        'packages.0.price must not be greater than 1000000000',
        'email must be an email',
        'email must be shorter than or equal to 120 characters',
      ]),
      'Periksa lagi isian harga, email.',
    );
    expect(pesanValidasi(['foo is bad']), 'Periksa lagi data yang diisi.');
  });

  test('Form rules match the server', () {
    expect(Validators.email('dinda@email'), isNotNull);
    expect(Validators.email('a@b.c'), isNotNull);
    expect(Validators.email(' dinda.r+1@mail.co.id '), isNull);
    expect(Validators.password('      '), isNotNull);
    expect(Validators.password('demo123'), isNull);
    expect(Validators.teks('ab', 'Nama', min: 2, maks: 3), isNull);
    expect(Validators.teks('abcd', 'Nama', maks: 3), contains('maksimal 3'));
  });

  test('Dates use the time zone of the device', () {
    final waktu = DateTime.utc(2026, 12, 28, 17, 30);
    final lokal = waktu.toLocal();
    expect(formatTanggal(waktu), '${lokal.day}/${lokal.month}/${lokal.year}');
  });
}

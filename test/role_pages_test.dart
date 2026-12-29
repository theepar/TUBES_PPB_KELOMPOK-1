import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tubes_ppb_kelompok_1/app/app.dart';
import 'package:tubes_ppb_kelompok_1/core/data/demo_store.dart';

http.Client _client(String role) => MockClient((request) async {
  final Object data = switch (request.url.path.split('/').last) {
    'csrf' => {'token': 'csrf'},
    'login' => {
      'id': 'user',
      'role': role,
      'name': 'Test User',
      'token': 'test',
      'location': 'Bandung',
      'balance': 895000,
    },
    'provider' => {
      'revenue': 125000,
      'purchaseCount': 2,
      'rating': 0,
      'reviewCount': 0,
    },
    'config' => <String, dynamic>{},
    'logs' => [
      {'details': 'Test event'},
    ],
    _ => [],
  };
  return http.Response(jsonEncode({'data': data}), 200);
});

void main() {
  for (final (role, home, profile, action) in [
    ('pencari', 'Pilihan untukmu', 'Profil pembeli', 'Daftar jadi penyedia'),
    ('penyedia', 'Total pendapatan', 'Profil penjual', 'Jasa saya'),
    ('admin', 'Panel admin', 'Profil admin', 'Log aktivitas'),
  ]) {
    testWidgets('$role home and profile show relevant actions', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final store = DemoStore.instance;
      await http.runWithClient(
        () => store.loginDemo(role),
        () => _client(role),
      );
      addTearDown(() => http.runWithClient(store.logout, () => _client(role)));
      await tester.pumpWidget(const SewaSkillApp());
      await tester.pumpAndSettle();
      Future<void> tap(Finder finder) async {
        await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      expect(find.text(home), findsOneWidget);
      if (role == 'pencari') {
        for (final label in ['Video', 'Desain', 'Koding', 'Menulis']) {
          await tap(find.text(label).first);
          expect(find.text('Pilihan untukmu'), findsNothing);
          await tap(find.text(label).first);
          expect(find.text('Pilihan untukmu'), findsOneWidget);
        }
        await tap(find.text('Cari jasa di katalog'));
        expect(find.byType(TextField), findsOneWidget);
        await tap(find.text('Beranda'));
        await tap(find.byTooltip('0 pesanan aktif'));
        expect(find.text('Riwayat Order'), findsOneWidget);
        await tap(find.text('Beranda'));
        await tap(find.byTooltip('Buka profil'));
      }
      if (role == 'penyedia') {
        expect(find.text('Rp 125.000'), findsOneWidget);
        expect(find.text('Pilihan untukmu'), findsNothing);
        await tap(find.byTooltip('Tambah jasa'));
        expect(find.text('Tambah Jasa'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tap(find.widgetWithText(Tab, 'Ulasan'));
        expect(find.text('Ulasan terbaru'), findsOneWidget);
        await tester.tap(find.text('Performa'));
        await tester.pumpAndSettle();
        expect(find.text('Sebaran rating'), findsOneWidget);
        await tester.tap(find.text('Pesanan'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lihat semua'));
        await tester.pumpAndSettle();
        expect(find.text('Riwayat Order'), findsOneWidget);
      }
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.text(profile), findsOneWidget);
      expect(find.text(action), findsOneWidget);
      if (role == 'admin') {
        expect(find.text('Hapus akun'), findsNothing);
        await tester.tap(find.text('Log aktivitas'));
        await tester.pumpAndSettle();
        expect(find.text('Test event'), findsOneWidget);
        await tap(find.text('Beranda'));
        await tap(find.text('Lihat semua').last);
        expect(find.text('Test event'), findsOneWidget);
      } else {
        expect(find.text('Saldo'), findsOneWidget);
        expect(find.text('Rp 895.000'), findsOneWidget);
        await tap(find.byTooltip('Edit profil'));
        expect(find.text('Simpan profil'), findsOneWidget);
        await tap(find.text('Batal'));
        await tap(find.text('Tentang SewaSkill'));
        await tap(find.text('Tutup'));
        await tap(find.text('Pengaturan akun'));
        await tap(find.text('Hapus akun'));
        expect(find.text('Hapus akun?'), findsOneWidget);
        await tap(find.text('Batal'));
        await tap(find.text('Keluar'));
        await tap(find.text('Batal'));
        await tap(find.text(action));
        expect(find.byType(AppBar), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tap(find.text('Jasa tersimpan'));
        expect(find.byType(AppBar), findsOneWidget);
        await tap(find.text('Profil'));
        await tap(
          find.text(role == 'penyedia' ? 'Pesanan masuk' : 'Pesanan saya'),
        );
        expect(find.text('Riwayat Order'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }
}

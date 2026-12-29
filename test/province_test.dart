import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tubes_ppb_kelompok_1/core/location/province.dart';
import 'package:tubes_ppb_kelompok_1/core/location/regions.dart';
import 'package:tubes_ppb_kelompok_1/core/widgets/province_picker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Legacy city names resolve to provinces without guessing ambiguous names',
    () {
      expect(provinces.toSet(), hasLength(38));
      expect(provinceOf('Bandung'), 'Jawa Barat');
      expect(provinceOf('Kota Surabaya'), 'Jawa Timur');
      expect(provinceOf('Jakarta'), 'DKI Jakarta');
      expect(provinceOf('Banjar'), isNull);
      expect(provinceOf('Kota Banjar'), 'Jawa Barat');
      expect(provinceOf('Kabupaten Banjar'), 'Kalimantan Selatan');
      expect(provinceOf('Bogor, Jawa Barat'), 'Jawa Barat');
      expect(provinceOf(''), isNull);
    },
  );
  test('Local boundaries resolve coordinates or return no match', () async {
    expect(await provinceAt(-6.9175, 107.6191), 'Jawa Barat');
    expect(await provinceAt(-6.2, 106.8167), 'DKI Jakarta');
    expect(await provinceAt(-8.65, 115.2167), 'Bali');
    expect(await provinceAt(0, 0), isNull);
  });
  testWidgets('Location is preselected and can be replaced', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProvincePicker(
            current: allProvinces,
            filter: true,
            locate: () async => 'Bali',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pilih Bali'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Jawa Barat');
    await tester.pump();
    await tester.tap(find.widgetWithText(ListTile, 'Jawa Barat'));
    await tester.pump();
    expect(find.text('Pilih Jawa Barat'), findsOneWidget);
  });
  testWidgets('Late GPS result preserves a manual selection', (tester) async {
    final gps = Completer<String?>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProvincePicker(current: null, locate: () => gps.future),
        ),
      ),
    );
    await tester.tap(find.text('Aceh'));
    gps.complete('Bali');
    await tester.pumpAndSettle();
    expect(find.text('Pilih Aceh'), findsOneWidget);
  });
  testWidgets('Manual choice remains available when detection fails', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProvincePicker(
            current: null,
            locate: () async => throw TimeoutException('timeout'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bali'));
    await tester.pump();
    expect(find.text('Pilih Bali'), findsOneWidget);
  });
}

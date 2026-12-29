import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tubes_ppb_kelompok_1/app/app.dart';

void main() {
  testWidgets('Sign-in controls toggle password visibility and registration', (
    tester,
  ) async {
    await tester.pumpWidget(const SewaSkillApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Lihat kata sandi'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField).last).obscureText,
      isFalse,
    );
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih provinsi'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).last).obscureText,
      isTrue,
    );
    await tester.tap(find.text('Sudah punya akun? Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih provinsi'), findsNothing);
  });
  for (final width in [150.0, 320.0, 390.0, 768.0]) {
    testWidgets('Login fits a width of $width', (tester) async {
      await tester.binding.setSurfaceSize(Size(width, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const SewaSkillApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Coba akun demo'), findsOneWidget);
      final buttons = ['Pembeli', 'Penjual', 'Admin'].map((name) {
        final button = find.widgetWithText(FilledButton, name);
        expect(button, findsOneWidget);
        return tester.getRect(button);
      }).toList();
      expect(buttons.last.right, lessThanOrEqualTo(width));
      if (width >= 320) {
        expect(buttons.first.top, buttons.last.top);
        expect(buttons.first.right, lessThan(buttons[1].left));
      } else {
        expect(buttons.first.bottom, lessThan(buttons[1].top));
      }
    });
  }
}

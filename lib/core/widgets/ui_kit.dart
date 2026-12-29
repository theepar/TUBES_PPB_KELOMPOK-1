import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Formats 150000 as "Rp 150.000".
String formatRupiah(int nilai) {
  final angka = nilai.abs().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '${nilai < 0 ? '-' : ''}Rp $angka';
}

/// Lays out children in as many equal columns as the width allows.
class ResponsiveGrid extends StatelessWidget {
  final double minItemWidth;
  final double gap;
  final int maxColumns;
  final List<Widget> children;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.minItemWidth = 280,
    this.gap = 16,
    this.maxColumns = 3,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = ((constraints.maxWidth + gap) / (minItemWidth + gap))
          .floor()
          .clamp(1, maxColumns);
      final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

/// Circle with the first letter of a name.
class InitialAvatar extends StatelessWidget {
  final String nama;
  final double radius;
  final Color background;
  final Color foreground;

  const InitialAvatar({
    super.key,
    required this.nama,
    this.radius = 24,
    this.background = const Color(0xFFE3EAFE),
    this.foreground = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: background,
    foregroundColor: foreground,
    child: Text(
      nama.isEmpty ? '?' : nama[0].toUpperCase(),
      style: TextStyle(fontSize: radius * 0.8, fontWeight: FontWeight.bold),
    ),
  );
}

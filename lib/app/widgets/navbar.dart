import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class Navbar extends StatelessWidget {
  final int selectedIndex;
  final bool admin;
  final ValueChanged<int> onDestinationSelected;

  const Navbar({
    super.key,
    this.admin = false,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  static const _adminItems = [
    ('Beranda', Icons.dashboard_outlined, Icons.dashboard_rounded),
    ('Akun', Icons.people_outline, Icons.people),
    ('Postingan', Icons.article_outlined, Icons.article),
    ('Profil', Icons.admin_panel_settings_outlined, Icons.admin_panel_settings),
  ];

  static const _items = [
    ('Beranda', Icons.home_outlined, Icons.home_rounded),
    ('Katalog', Icons.search_rounded, Icons.search_rounded),
    ('Riwayat', Icons.receipt_long_outlined, Icons.receipt_long_rounded),
    ('Favorit', Icons.favorite_border_rounded, Icons.favorite_rounded),
    ('Profil', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  static TextStyle _label(Set<WidgetState> states) {
    final aktif = states.contains(WidgetState.selected);
    return TextStyle(
      fontSize: 12,
      fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
      color: aktif ? AppColors.primary : AppColors.inkSoft,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFE7E5E1))),
      ),
      child: NavigationBar(
        height: 68,
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFFE3EAFE),
        labelTextStyle: WidgetStateProperty.resolveWith(_label),
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: [
          for (final (label, icon, iconAktif) in (admin ? _adminItems : _items))
            NavigationDestination(
              icon: Icon(icon, color: AppColors.inkSoft),
              selectedIcon: Icon(iconAktif, color: AppColors.primary),
              label: label,
            ),
        ],
      ),
    );
  }
}

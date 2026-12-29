import 'package:flutter/material.dart';

import '../../../app/widgets/navbar.dart';
import '../../../core/data/demo_store.dart';
import '../../../core/widgets/demo_ui.dart';
import 'admin_dashboard_page.dart';
import 'admin_akun_page.dart';
import 'admin_postingan_page.dart';
import 'admin_keamanan_page.dart';

class AdminShellPage extends StatefulWidget {
  const AdminShellPage({super.key});
  @override
  State<AdminShellPage> createState() => _AdminShellPageState();
}

class _AdminShellPageState extends State<AdminShellPage> {
  int _index = 0;
  int _logRequest = 0;
  void _pilih(int index) {
    setState(() => _index = index);
    DemoStore.instance.segarkanOtomatis();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: TarikSegarkan(
      child: IndexedStack(
        index: _index,
        children: [
          AdminDashboardPage(
            onAkun: () => _pilih(1),
            onPostingan: () => _pilih(2),
            onKeamanan: () => _pilih(3),
            onLogs: () => setState(() {
              _index = 3;
              _logRequest++;
            }),
          ),
          const AdminAkunPage(),
          const AdminPostinganPage(),
          AdminKeamananPage(
            onAccounts: () => _pilih(1),
            key: ValueKey(_logRequest),
            showLogs: _logRequest > 0,
          ),
        ],
      ),
    ),
    bottomNavigationBar: Navbar(
      admin: true,
      selectedIndex: _index,
      onDestinationSelected: _pilih,
    ),
  );
}

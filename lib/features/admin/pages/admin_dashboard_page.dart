import 'package:flutter/material.dart';

import '../../../app/app_route.dart';
import '../../../core/data/demo_store.dart';
import '../../../core/data/talent_data.dart';
import '../../../core/theme/app_colors.dart';
import 'admin_pembelian_page.dart';
import '../../beranda/widgets/order_preview.dart';

class AdminDashboardPage extends StatelessWidget {
  final VoidCallback onAkun, onPostingan, onKeamanan, onLogs;
  const AdminDashboardPage({
    super.key,
    required this.onAkun,
    required this.onPostingan,
    required this.onKeamanan,
    required this.onLogs,
  });
  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final pending =
            store.orders.where((o) => o.status == 'menunggu_admin').toList()
              ..sort((a, b) => a.tanggal.compareTo(b.tanggal));
        final blocked = store.users.where((u) => u.status == 'diblokir').length;
        final published = daftarTalent.where((t) => t.tampil).length;
        final closed = store.orders.where((o) => o.sudahAkhir).length;
        final total = store.orders.length;
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Panel admin',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 26,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: onKeamanan,
                    tooltip: 'Profil dan keamanan',
                    icon: const Icon(Icons.admin_panel_settings_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _shortcut(
                    Icons.people_outline,
                    'Akun',
                    store.users.length,
                    onAkun,
                  ),
                  const SizedBox(width: 8),
                  _shortcut(
                    Icons.article_outlined,
                    'Jasa aktif',
                    published,
                    onPostingan,
                  ),
                  const SizedBox(width: 8),
                  _shortcut(
                    Icons.person_off_outlined,
                    'Diblokir',
                    blocked,
                    onKeamanan,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _overview(total, closed, pending.length),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Perlu ditinjau',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      AppRoute(builder: (_) => const AdminPembelianPage()),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    child: const Text('Lihat semua'),
                  ),
                ],
              ),
              if (pending.isEmpty)
                const Text('Tidak ada pesanan yang menunggu persetujuan.')
              else
                Card(
                  child: Column(
                    children: [
                      for (final (i, order) in pending.take(3).indexed) ...[
                        if (i > 0) const Divider(height: 1, indent: 66),
                        OrderPreview(order: order, admin: true),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 22),
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 10, 2),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Aktivitas terbaru',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: onLogs,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                            ),
                            child: const Text('Lihat semua'),
                          ),
                        ],
                      ),
                    ),
                    if (store.aktivitasKeamanan.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Belum ada aktivitas.'),
                      ),
                    for (final (index, log)
                        in store.aktivitasKeamanan.take(3).indexed) ...[
                      if (index > 0)
                        const Divider(
                          height: 1,
                          indent: 62,
                          endIndent: 16,
                          color: Color(0xFFE7EBF2),
                        ),
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        horizontalTitleGap: 10,
                        minLeadingWidth: 32,
                        leading: const CircleAvatar(
                          radius: 16,
                          backgroundColor: Color(0xFFEAF0FF),
                          child: Icon(
                            Icons.history,
                            size: 18,
                            color: AppColors.primary,
                          ),
                        ),
                        title: Text(
                          log,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14, height: 1.4),
                        ),
                        onTap: onLogs,
                      ),
                    ],
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _shortcut(
    IconData icon,
    String label,
    int count,
    VoidCallback action,
  ) => Expanded(
    child: Card(
      child: InkWell(
        onTap: action,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(height: 6),
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppColors.inkSoft),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _overview(int total, int closed, int pending) {
    final rest = total - closed - pending;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 94,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: CircularProgressIndicator(
                    value: total == 0 ? 0 : (closed + pending) / total,
                    color: const Color(0xFFABC0FF),
                    backgroundColor: Colors.white24,
                    strokeWidth: 9,
                  ),
                ),
                Positioned.fill(
                  child: CircularProgressIndicator(
                    value: total == 0 ? 0 : closed / total,
                    color: AppColors.primary,
                    backgroundColor: Colors.transparent,
                    strokeWidth: 9,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$total',
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      'Pesanan',
                      style: TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 22),
          Expanded(
            child: Column(
              children: [
                _legend('Ditutup', closed, AppColors.primary),
                _legend('Ditinjau', pending, const Color(0xFFABC0FF)),
                _legend('Lainnya', rest, Colors.white24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legend(String title, int count, Color color) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Icon(Icons.circle, size: 10, color: color),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ),
        Text(
          '$count',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

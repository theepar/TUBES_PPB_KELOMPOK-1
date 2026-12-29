import 'package:flutter/material.dart';

import '../../../core/data/demo_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/demo_ui.dart';
import '../../profil/widgets/profile_header.dart';

class AdminKeamananPage extends StatelessWidget {
  final bool showLogs;
  final VoidCallback onAccounts;
  const AdminKeamananPage({
    super.key,
    required this.onAccounts,
    this.showLogs = false,
  });
  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final user = store.pengguna;
            if (user == null || !store.isAdmin) return const SizedBox.shrink();
            final blocked = store.users
                .where((u) => u.status == 'diblokir')
                .length;
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                ProfileHeader(user: user),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Card(
                            color: const Color(0xFFEAF0FF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.verified_user_outlined,
                                    color: AppColors.primary,
                                  ),
                                  SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Perlindungan akun',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          'Akun admin tidak dapat diblokir atau diubah perannya.',
                                          style: TextStyle(
                                            color: AppColors.inkSoft,
                                            fontSize: 13,
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          const Text(
                            'Keamanan',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.people_outline),
                              title: const Text('Kelola akun'),
                              subtitle: Text(
                                '${store.users.length} akun, $blocked diblokir',
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: onAccounts,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Card(
                            child: ExpansionTile(
                              initiallyExpanded: showLogs,
                              shape: const Border(),
                              collapsedShape: const Border(),
                              leading: const Icon(Icons.history),
                              title: const Text('Log aktivitas'),
                              subtitle: Text(
                                '${store.aktivitasKeamanan.length} catatan',
                              ),
                              children: [
                                if (store.aktivitasKeamanan.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Text('Belum ada aktivitas.'),
                                  ),
                                for (final log in store.aktivitasKeamanan)
                                  ListTile(
                                    title: Text(
                                      log,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          TextButton.icon(
                            onPressed: () async {
                              if (await konfirmasi(
                                    context,
                                    'Keluar dari akun admin?',
                                    'Sesi admin akan ditutup.',
                                    aksi: 'Keluar',
                                  ) &&
                                  context.mounted) {
                                await jalankanAksi(context, store.logout);
                              }
                            },
                            icon: const Icon(Icons.logout),
                            label: const Text('Keluar'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

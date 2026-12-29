import '../../../core/widgets/province_picker.dart';
import '../../../app/app_route.dart';

import 'package:flutter/material.dart';

import '../../../core/models/pengguna.dart';
import '../../../core/data/demo_store.dart';
import '../../../core/utils/validators.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../core/widgets/danger_button.dart';
import '../../../core/widgets/demo_ui.dart';
import '../../jasa/pages/jasa_saya_page.dart';
import 'daftar_penyedia_page.dart';
import '../widgets/profile_header.dart';

class ProfilPage extends StatelessWidget {
  final Pengguna pengguna;
  final VoidCallback onOrders, onFavorites;
  const ProfilPage({
    super.key,
    required this.pengguna,
    required this.onOrders,
    required this.onFavorites,
  });

  Future<void> _edit(BuildContext context, Pengguna user) async {
    var nama = user.nama;
    var lokasi = user.lokasi;
    final form = GlobalKey<FormState>();
    await showDialog<void>(
      animationStyle: AnimationStyle.noAnimation,
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        constraints: const BoxConstraints(maxWidth: 560),
        titlePadding: const EdgeInsets.fromLTRB(28, 28, 28, 8),
        contentPadding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
        actionsPadding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
        title: const Text('Edit profil'),
        content: SizedBox(
          width: 504,
          child: SingleChildScrollView(
            child: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: nama,
                    decoration: const InputDecoration(labelText: 'Nama'),
                    onChanged: (v) => nama = v,
                    validator: (v) =>
                        Validators.teks(v, 'Nama', min: 2, maks: 80),
                  ),
                  const SizedBox(height: 24),
                  ProvinceField(initial: lokasi, onChanged: (v) => lokasi = v),
                ],
              ),
            ),
          ),
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () async {
                    if (!form.currentState!.validate()) return;
                    final ok = await jalankanAksi(
                      context,
                      () => DemoStore.instance.editProfil(
                        nama,
                        lokasi,
                        user.warnaAvatar,
                      ),
                    );
                    if (ok && ctx.mounted) {
                      Navigator.pop(ctx);
                    }
                  },
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Simpan profil'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _tentang(BuildContext context) {
    showDialog<void>(
      animationStyle: AnimationStyle.noAnimation,
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        title: const Text('Tentang SewaSkill'),
        content: const SizedBox(
          width: 480,
          child: Text(
            'SewaSkill menghubungkan pencari jasa dengan talent untuk berbagai kebutuhan digital, mulai dari desain, video, penulisan, hingga belajar koding.\n\nTemukan jasa sesuai kebutuhanmu, pilih paket layanan, dan pantau proses pengerjaannya dalam satu aplikasi.',
            style: TextStyle(height: 1.6),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final user = store.pengguna ?? pengguna;
        final seller = store.isPenyedia;
        final stats = store.statistikPenyedia();
        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ProfileHeader(user: user, onEdit: () => _edit(context, user)),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (seller) ...[
                            Row(
                              children: [
                                _metric('${stats.totalDibeli}', 'Terjual'),
                                const SizedBox(
                                  height: 30,
                                  child: VerticalDivider(
                                    color: AppColors.track,
                                  ),
                                ),
                                _metric(
                                  stats.jumlahUlasan == 0
                                      ? '-'
                                      : stats.rating.toStringAsFixed(1),
                                  'Rating',
                                ),
                                const SizedBox(
                                  height: 30,
                                  child: VerticalDivider(
                                    color: AppColors.track,
                                  ),
                                ),
                                _metric('${stats.jumlahUlasan}', 'Ulasan'),
                              ],
                            ),
                            const SizedBox(height: 18),
                          ],
                          _business(context, user, store),
                          if (!seller) ...[
                            const SizedBox(height: 14),
                            Card(
                              color: const Color(0xFFE5EDFF),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                leading: const Icon(Icons.storefront_outlined),
                                title: const Text(
                                  'Daftar jadi penyedia',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                subtitle: const Text(
                                  'Tawarkan keahlianmu di SewaSkill',
                                  style: TextStyle(fontSize: 13),
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => Navigator.push(
                                  context,
                                  AppRoute(
                                    builder: (_) => const DaftarPenyediaPage(),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          _account(context, store),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: () => _logout(context, store),
                            icon: const Icon(Icons.logout),
                            label: const Text('Keluar'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _metric(String value, String label) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
        ),
      ],
    ),
  );

  Widget _business(BuildContext context, Pengguna user, DemoStore store) {
    final seller = store.isPenyedia;
    final orders = store.orders
        .where(
          (o) =>
              !o.sudahAkhir &&
              (seller
                  ? o.sellerId == user.id
                  : o.buyerId == user.id && !o.disembunyikanBuyer),
        )
        .length;
    return Card(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFFEAF0FF),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: [
                const Text(
                  'Saldo',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                Text(
                  formatRupiah(user.saldo),
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (seller)
                _shortcut(
                  Icons.storefront_outlined,
                  'Jasa saya',
                  '${store.statistikPenyedia().perJasa.length} jasa',
                  () => Navigator.push(
                    context,
                    AppRoute(
                      builder: (_) =>
                          const TarikSegarkan(child: JasaSayaPage()),
                    ),
                  ),
                ),
              if (seller)
                const SizedBox(
                  height: 46,
                  child: VerticalDivider(color: AppColors.track),
                ),
              _shortcut(
                Icons.receipt_long_outlined,
                seller ? 'Pesanan masuk' : 'Pesanan saya',
                '$orders aktif',
                onOrders,
              ),
              if (!seller) ...[
                const SizedBox(
                  height: 46,
                  child: VerticalDivider(color: AppColors.track),
                ),
                _shortcut(
                  Icons.favorite_border,
                  'Jasa tersimpan',
                  '${store.favorit.length} favorit',
                  onFavorites,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _shortcut(
    IconData icon,
    String text,
    String caption,
    VoidCallback onTap,
  ) => Expanded(
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(height: 6),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              caption,
              style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _account(BuildContext context, DemoStore store) {
    return Card(
      child: Column(
        children: [
          if (store.isPenyedia) ...[
            ListTile(
              leading: const Icon(Icons.favorite_border),
              title: const Text('Jasa tersimpan'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${store.favorit.length}'),
                  const Icon(Icons.chevron_right),
                ],
              ),
              onTap: onFavorites,
            ),
            const Divider(height: 1, indent: 60),
          ],
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Tentang SewaSkill'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _tentang(context),
          ),
          const Divider(height: 1, indent: 60),
          ExpansionTile(
            shape: const Border(),
            collapsedShape: const Border(),
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Pengaturan akun'),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              SizedBox(
                width: double.infinity,
                child: DangerButton(
                  icon: Icons.delete_outline_rounded,
                  label: 'Hapus akun',
                  onPressed: () => _delete(context, store),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context, DemoStore store) async {
    if (await konfirmasi(
          context,
          'Keluar dari akun?',
          'Sesi saat ini akan ditutup.',
          aksi: 'Keluar',
        ) &&
        context.mounted) {
      await jalankanAksi(context, store.logout);
    }
  }

  Future<void> _delete(BuildContext context, DemoStore store) async {
    if (await konfirmasi(
          context,
          'Hapus akun?',
          'Akun, jasa, ulasan, dan favoritmu akan dihapus permanen. Riwayat pesanan tetap tersimpan.',
          aksi: 'Hapus',
        ) &&
        context.mounted) {
      await jalankanAksi(context, store.hapusAkunSendiri);
    }
  }
}

import 'package:flutter/material.dart';

import '../../../core/data/demo_store.dart';
import '../../../core/widgets/demo_ui.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../app/app_route.dart';
import '../../jasa/pages/jasa_saya_page.dart';
import '../../../core/models/statistik_penyedia.dart';
import '../../../core/models/pesanan.dart';
import 'order_preview.dart';
import '../../../core/theme/app_colors.dart';

/// Ringkasan usaha untuk akun penyedia. Tidak menampilkan apa pun untuk role lain.
class DashboardPenyedia extends StatefulWidget {
  final VoidCallback onOrders, onAdd, onProfile;
  const DashboardPenyedia({
    super.key,
    required this.onOrders,
    required this.onAdd,
    required this.onProfile,
  });

  @override
  State<DashboardPenyedia> createState() => _DashboardPenyediaState();
}

class _DashboardPenyediaState extends State<DashboardPenyedia> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final store = DemoStore.instance;
    if (!store.isPenyedia) return const SizedBox.shrink();
    final user = store.pengguna!;
    final data = store.statistikPenyedia();
    final orders = store.orders.where((o) => o.sellerId == user.id).toList()
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));
    final active = orders.where((o) => !o.sudahAkhir).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      children: [
        Row(
          children: [
            IconButton(
              onPressed: widget.onProfile,
              tooltip: 'Buka profil',
              padding: EdgeInsets.zero,
              icon: InitialAvatar(
                nama: user.nama,
                radius: 22,
                background: Color(user.warnaAvatar),
                foreground: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    user.lokasi,
                    style: const TextStyle(
                      color: AppColors.inkSoft,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            IconButton.filled(
              onPressed: widget.onAdd,
              tooltip: 'Tambah jasa',
              icon: const Icon(Icons.add, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _summary(data, orders),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: _metric('Terjual', '${data.totalDibeli}')),
            Expanded(
              child: _metric(
                'Rating',
                data.jumlahUlasan == 0 ? '-' : data.rating.toStringAsFixed(1),
              ),
            ),
            Expanded(child: _metric('Ulasan', '${data.jumlahUlasan}')),
          ],
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () => Navigator.push(
            context,
            AppRoute(
              builder: (_) => const TarikSegarkan(child: JasaSayaPage()),
            ),
          ),
          icon: const Icon(Icons.storefront_outlined),
          label: Text('Jasa saya (${data.perJasa.length})'),
        ),
        const SizedBox(height: 18),
        DefaultTabController(
          length: 3,
          initialIndex: tab,
          child: TabBar(
            onTap: (value) => setState(() => tab = value),
            labelPadding: EdgeInsets.zero,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.inkSoft,
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: const [
              Tab(text: 'Pesanan'),
              Tab(text: 'Performa'),
              Tab(text: 'Ulasan'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (tab == 0) ...[
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Pesanan masuk',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: widget.onOrders,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                child: const Text('Lihat semua'),
              ),
            ],
          ),
          if (active.isEmpty)
            const _Kosong('Belum ada pesanan aktif.')
          else
            Card(
              child: Column(
                children: [
                  for (final (i, order) in active.take(4).indexed) ...[
                    if (i > 0) const Divider(height: 1, indent: 66),
                    OrderPreview(order: order),
                  ],
                ],
              ),
            ),
        ] else if (tab == 1) ...[
          _section('Pembelian per jasa', _pembelianPerJasa(data)),
          const SizedBox(height: 18),
          _section('Sebaran rating', _sebaranRating(data)),
        ] else
          _section('Ulasan terbaru', _ulasanTerbaru(store, data)),
      ],
    );
  }

  Widget _section(String title, Widget content) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 16),
      content,
    ],
  );

  Widget _metric(String label, String value) => Column(
    children: [
      Text(
        value,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      Text(
        label,
        style: const TextStyle(color: AppColors.inkSoft, fontSize: 13),
      ),
    ],
  );

  Widget _summary(StatistikPenyedia data, List<Pesanan> orders) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.ink,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Total pendapatan', style: TextStyle(color: Colors.white70)),
        Text(
          formatRupiah(data.pendapatan),
          style: const TextStyle(
            fontSize: 30,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (orders.isNotEmpty) ...[const SizedBox(height: 18), _chart(orders)],
      ],
    ),
  );

  Widget _chart(List<Pesanan> orders) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final end = orders.first.tanggal.toLocal();
    final period = List.generate(
      6,
      (i) => DateTime(end.year, end.month - 5 + i),
    );
    final counts = period
        .map(
          (month) => orders.where((order) {
            final time = order.tanggal.toLocal();
            return time.year == month.year && time.month == month.month;
          }).length,
        )
        .toList();
    final maximum = counts.reduce((a, b) => a > b ? a : b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pesanan masuk hingga ${months[end.month - 1]} ${end.year}',
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, count) in counts.indexed)
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '$count',
                      style: const TextStyle(fontSize: 12, color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: count == 0 ? 1 : 52 * count / maximum,
                      width: 22,
                      decoration: BoxDecoration(
                        color: count == 0
                            ? Colors.white24
                            : i == 5
                            ? AppColors.primary
                            : const Color(0xFF94AFFF),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      months[period[i].month - 1],
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _pembelianPerJasa(StatistikPenyedia data) {
    if (data.perJasa.isEmpty) {
      return const _Kosong(
        'Belum ada jasa. Tambahkan jasa untuk mulai dibeli.',
      );
    }
    final terbanyak = data.perJasa.fold<int>(
      0,
      (m, j) => j.terbeli > m ? j.terbeli : m,
    );
    return Column(
      children: [
        for (final j in data.perJasa)
          _Batang(
            label: j.talent.bidang,
            nilai: j.terbeli,
            maksimum: terbanyak,
            lebarLabel: 128,
          ),
      ],
    );
  }

  Widget _sebaranRating(StatistikPenyedia data) {
    if (data.jumlahUlasan == 0) {
      return const _Kosong('Belum ada ulasan.');
    }
    final terbanyak = data.sebaranBintang.fold<int>(0, (m, n) => n > m ? n : m);
    return Column(
      children: [
        for (var bintang = 5; bintang >= 1; bintang--)
          _Batang(
            label: '$bintang bintang',
            nilai: data.sebaranBintang[bintang - 1],
            maksimum: terbanyak,
            lebarLabel: 72,
          ),
      ],
    );
  }

  Widget _ulasanTerbaru(DemoStore store, StatistikPenyedia data) {
    if (data.ulasanTerbaru.isEmpty) {
      return const _Kosong('Belum ada ulasan.');
    }
    return Column(
      children: [
        for (final r in data.ulasanTerbaru)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: AppColors.star,
                    ),
                    Text(
                      '${r.rating}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        store.namaUser(r.userId),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        r.komentar,
                        style: const TextStyle(
                          color: AppColors.inkSoft,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Kosong extends StatelessWidget {
  final String teks;
  const _Kosong(this.teks);
  @override
  Widget build(BuildContext context) =>
      Text(teks, style: const TextStyle(color: AppColors.inkSoft));
}

/// Batang horizontal satu warna. Angka selalu tertulis di ujung batang.
class _Batang extends StatelessWidget {
  final String label;
  final int nilai;
  final int maksimum;
  final double lebarLabel;
  const _Batang({
    required this.label,
    required this.nilai,
    required this.maksimum,
    required this.lebarLabel,
  });

  @override
  Widget build(BuildContext context) {
    final rasio = maksimum == 0 ? 0.0 : nilai / maksimum;
    return Semantics(
      label: '$label: $nilai',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            SizedBox(
              width: lebarLabel,
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) => Stack(
                  children: [
                    Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.track,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    Container(
                      height: 10,
                      width: c.maxWidth * rasio,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.horizontal(
                          right: Radius.circular(5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 28,
              child: Text(
                '$nilai',
                textAlign: TextAlign.end,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

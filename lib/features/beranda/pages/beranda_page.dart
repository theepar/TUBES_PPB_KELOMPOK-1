import '../../../core/widgets/province_picker.dart';
import '../../../core/location/province.dart';
import '../../../app/app_route.dart';

import 'package:flutter/material.dart';

import '../../../core/models/pengguna.dart';
import '../../../core/models/talent.dart';
import '../../../core/data/demo_store.dart';
import '../../../core/data/talent_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../jasa/pages/detail_jasa_page.dart';
import '../../../core/network/api_client.dart';
import '../widgets/dashboard_penyedia.dart';

class BerandaPage extends StatefulWidget {
  final Pengguna pengguna;
  final VoidCallback onBukaKatalog, onOrders, onProfile, onAdd;

  const BerandaPage({
    super.key,
    required this.pengguna,
    required this.onBukaKatalog,
    required this.onOrders,
    required this.onProfile,
    required this.onAdd,
  });

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  String _kebutuhan = 'Semua';

  List<Talent> get _rekomendasi {
    const kataKunci = {
      'Semua': '',
      'Konten video': 'video',
      'Desain': 'desain',
      'Belajar koding': 'koding',
      'Menulis': 'konten',
    };
    final kata = kataKunci[_kebutuhan]!;
    final hasil = daftarTalent.where((t) {
      if (!t.tampil) return false;
      final filter = DemoStore.instance.province;
      if (filter != allProvinces && provinceOf(t.lokasi) != filter) {
        return false;
      }
      if (kata.isEmpty) return true;
      return t.category.toLowerCase() == kata ||
          t.bidang.toLowerCase().contains(kata) ||
          (_kebutuhan == 'Menulis' &&
              t.bidang.toLowerCase().contains('penulisan'));
    }).toList();
    hasil.sort((a, b) => b.rating.compareTo(a.rating));
    return hasil.take(4).toList();
  }

  Future<void> _openDetail(Talent talent) async {
    await Navigator.push(
      context,
      AppRoute(builder: (_) => DetailJasaPage(talent: talent)),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: DemoStore.instance,
      builder: (context, _) => _buildPage(context),
    );
  }

  Widget _buildPage(BuildContext context) {
    final store = DemoStore.instance;
    final user = widget.pengguna;
    if (store.isPenyedia) {
      return SafeArea(
        child: DashboardPenyedia(
          onAdd: widget.onAdd,
          onOrders: widget.onOrders,
          onProfile: widget.onProfile,
        ),
      );
    }
    final active = store.orders
        .where(
          (o) => o.buyerId == user.id && !o.sudahAkhir && !o.disembunyikanBuyer,
        )
        .length;
    final services = _rekomendasi;
    final recent = store.riwayatDilihat
        .map(
          (id) => daftarTalent.where((t) => t.id == id && t.tampil).firstOrNull,
        )
        .whereType<Talent>()
        .firstOrNull;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _buyerHeader(active),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _categories(),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _kebutuhan == 'Semua' ? 'Pilihan untukmu' : _kebutuhan,
                        style: _heading,
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onBukaKatalog,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      child: const Text('Lihat semua'),
                    ),
                  ],
                ),
                if (services.isEmpty) ...[
                  const Text('Belum ada jasa yang cocok.'),
                  if (store.province != allProvinces)
                    TextButton(
                      onPressed: () => store.filterProvince(allProvinces),
                      child: const Text('Cari di semua provinsi'),
                    ),
                  if (_kebutuhan != 'Semua')
                    TextButton(
                      onPressed: () => setState(() => _kebutuhan = 'Semua'),
                      child: const Text('Atur ulang pilihan'),
                    ),
                ] else
                  ResponsiveGrid(
                    maxColumns: 2,
                    minItemWidth: MediaQuery.textScalerOf(context).scale(134),
                    gap: 12,
                    children: [
                      for (final service in services) _product(service),
                    ],
                  ),
                if (recent != null &&
                    (store.province == allProvinces ||
                        recent.lokasi == store.province)) ...[
                  const SizedBox(height: 24),
                  const Text('Terakhir dilihat', style: _heading),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: SizedBox(
                      width: 58,
                      height: 52,
                      child: _cover(recent),
                    ),
                    title: Text(recent.bidang),
                    subtitle: Text(recent.nama),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openDetail(recent),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _heading = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.bold,
    color: AppColors.ink,
  );

  Widget _buyerHeader(int active) {
    final user = widget.pengguna;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: const BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: widget.onProfile,
                tooltip: 'Buka profil',
                padding: EdgeInsets.zero,
                icon: InitialAvatar(nama: user.nama, radius: 21),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, ${user.nama}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    InkWell(
                      onTap: () async {
                        final store = DemoStore.instance;
                        final result = await chooseProvince(
                          context,
                          current: store.province,
                          filter: true,
                        );
                        if (result != null && mounted) {
                          store.filterProvince(result);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: Colors.white70,
                              size: 15,
                            ),
                            Flexible(
                              child: Text(
                                DemoStore.instance.province,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.expand_more,
                              color: Colors.white70,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: widget.onOrders,
                tooltip: '$active pesanan aktif',
                icon: Badge.count(
                  count: active,
                  isLabelVisible: active > 0,
                  backgroundColor: AppColors.primary,
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Jasa apa yang kamu cari?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14),
              leading: const Icon(Icons.search_rounded),
              title: const Text(
                'Cari jasa di katalog',
                style: TextStyle(fontSize: 15, color: AppColors.inkSoft),
              ),
              trailing: const Icon(Icons.arrow_forward_rounded, size: 19),
              onTap: widget.onBukaKatalog,
            ),
          ),
        ],
      ),
    );
  }

  Widget _categories() {
    const items = [
      ('Konten video', 'Video', Icons.movie_creation_outlined),
      ('Desain', 'Desain', Icons.draw_outlined),
      ('Belajar koding', 'Koding', Icons.code_rounded),
      ('Menulis', 'Menulis', Icons.edit_note_rounded),
    ];
    return LayoutBuilder(
      builder: (context, bounds) {
        final minWidth = MediaQuery.textScalerOf(context).scale(54);
        final columns = (bounds.maxWidth / minWidth).floor().clamp(
          1,
          items.length,
        );
        return Wrap(
          runSpacing: 8,
          children: [
            for (final (key, label, icon) in items)
              SizedBox(
                width: bounds.maxWidth / columns,
                child: Semantics(
                  selected: _kebutuhan == key,
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(
                      () => _kebutuhan = _kebutuhan == key ? 'Semua' : key,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: key == _kebutuhan
                                ? AppColors.primary
                                : const Color(0xFFEAF0FF),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            icon,
                            color: key == _kebutuhan
                                ? Colors.white
                                : AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: key == _kebutuhan
                                ? AppColors.primary
                                : AppColors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _cover(Talent talent) => ClipRRect(
    borderRadius: BorderRadius.circular(13),
    child: _gambar(talent),
  );

  /// Shows the uploaded cover. Services without one use a bundled image of
  /// their category, so the cover is never empty.
  Widget _gambar(Talent talent) {
    final kategori = gambarKategori.containsKey(talent.category)
        ? talent.category
        : 'desain';
    final bawaan = Image.asset(
      'assets/kategori/$kategori.webp',
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    );
    final uri = Uri.tryParse(talent.image);
    final url = uri == null
        ? null
        : Uri.parse(ApiClient.instance.baseUrl).resolveUri(uri);
    if (talent.image.isEmpty ||
        gambarKategori.containsValue(talent.image) ||
        url == null ||
        (url.scheme != 'https' && url.host != 'localhost')) {
      return bawaan;
    }
    return Image.network(
      url.toString(),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stack) => bawaan,
    );
  }

  Widget _product(Talent talent) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => _openDetail(talent),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(aspectRatio: 1.36, child: _cover(talent)),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        talent.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.inkSoft,
                        ),
                      ),
                    ),
                    if (talent.jumlahUlasan > 0) ...[
                      const Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: AppColors.star,
                      ),
                      Text(
                        talent.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(15) * 2.7,
                  child: Text(
                    talent.bidang,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  talent.paketLayanan.isEmpty
                      ? 'Paket belum tersedia'
                      : formatRupiah(talent.hargaMulai),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

import '../../../core/widgets/service_cover.dart';
import '../../../app/app_route.dart';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/talent.dart';
import '../../../core/theme/app_colors.dart';
import '../../order/pages/order_page.dart';
import '../../../core/data/demo_store.dart';
import '../../../core/utils/validators.dart';
import '../../../core/models/ulasan.dart';
import '../../../core/widgets/demo_ui.dart';
import '../../../core/widgets/app_select.dart';
import '../../../core/widgets/choice_pill.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../core/data/talent_data.dart';

class DetailJasaPage extends StatefulWidget {
  final Talent talent;

  const DetailJasaPage({super.key, required this.talent});

  @override
  State<DetailJasaPage> createState() => _DetailJasaPageState();
}

class _DetailJasaPageState extends State<DetailJasaPage> {
  String? _paket;
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await _muat();
      if (widget.talent.tampil) {
        await DemoStore.instance.catatDilihat(widget.talent.id);
      }
    });
  }

  Future<void> _muat() async {
    if (!mounted) return;
    setState(() => _memuat = true);
    await muatData(
      context,
      () => DemoStore.instance.muatDetail(widget.talent.id),
    );
    if (mounted) setState(() => _memuat = false);
  }

  Future<void> _editUlasan(String talentId, {Ulasan? review}) async {
    var rating = review?.rating ?? 5;
    var komentar = review?.komentar ?? '';
    final form = GlobalKey<FormState>();
    await showDialog<void>(
      animationStyle: AnimationStyle.noAnimation,
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          constraints: const BoxConstraints(maxWidth: 560),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          contentPadding: const EdgeInsets.all(24),
          actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          title: Text(review == null ? 'Tulis ulasan' : 'Edit ulasan'),
          content: SizedBox(
            width: 512,
            child: SingleChildScrollView(
              child: Form(
                key: form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Bagaimana pengalamanmu dengan jasa ini?',
                      style: TextStyle(color: AppColors.inkSoft, height: 1.5),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              for (var i = 1; i <= 5; i++)
                                Expanded(
                                  child: Semantics(
                                    selected: i == rating,
                                    child: IconButton(
                                      tooltip: '$i bintang',
                                      style: IconButton.styleFrom(
                                        minimumSize: const Size(48, 52),
                                        padding: const EdgeInsets.all(8),
                                      ),
                                      onPressed: () =>
                                          setState(() => rating = i),
                                      icon: Icon(
                                        i <= rating
                                            ? Icons.star_rounded
                                            : Icons.star_outline_rounded,
                                        color: AppColors.star,
                                        size: 28,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$rating dari 5 bintang',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      initialValue: komentar,
                      minLines: 4,
                      maxLines: 6,
                      maxLength: 2000,
                      decoration: const InputDecoration(
                        labelText: 'Komentar',
                        hintText: 'Ceritakan hasil pekerjaan dan pengalamanmu.',
                        alignLabelWithHint: true,
                      ),
                      onChanged: (value) => komentar = value,
                      validator: (value) =>
                          Validators.teks(value, 'Komentar', maks: 2000),
                    ),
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
                      final berhasil = await jalankanAksi(
                        this.context,
                        () => DemoStore.instance.simpanUlasan(
                          talentId,
                          rating,
                          komentar,
                          id: review?.id,
                        ),
                      );
                      if (berhasil && ctx.mounted) {
                        Navigator.pop(ctx);
                      }
                    },
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Simpan ulasan'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _lihatPortfolio(BuildContext context, String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty) {
      pesanInfo(context, 'Alamat portfolio tidak valid');
      return;
    }
    try {
      final terbuka = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      );
      if (!terbuka && context.mounted) {
        pesanInfo(context, 'Portfolio belum bisa dibuka');
      }
    } catch (_) {
      if (context.mounted) pesanInfo(context, 'Portfolio belum bisa dibuka');
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: DemoStore.instance,
    builder: (context, _) => _buildPage(context),
  );

  Widget _buildPage(BuildContext context) {
    final store = DemoStore.instance;
    final t =
        daftarTalent.where((t) => t.id == widget.talent.id).firstOrNull ??
        widget.talent;
    if (t.paketLayanan.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Jasa')),
        body: const Center(child: Text('Pilihan layanan belum tersedia')),
      );
    }
    final pilihan = t.paketLayanan.firstWhere(
      (p) => p.nama == _paket,
      orElse: () => t.paketLayanan.first,
    );
    final reviews = store.ulasanJasa(t.id);
    final ulasanku = reviews
        .where((r) => r.userId == store.pengguna?.id)
        .firstOrNull;
    final punyaPortfolio = t.portfolioUrl != null && t.portfolioUrl!.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: const Text(
          'Detail Jasa',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: AppColors.ink,
          ),
        ),
        centerTitle: true,
        actions: [
          if (t.tampil)
            IconButton(
              tooltip: store.favorit.contains(t.id)
                  ? 'Hapus favorit'
                  : 'Tambah favorit',
              onPressed: () =>
                  jalankanAksi(context, () => store.toggleFavorit(t.id)),
              icon: Icon(
                store.favorit.contains(t.id)
                    ? Icons.favorite
                    : Icons.favorite_border,
              ),
            ),
        ],
      ),
      bottomNavigationBar: store.isPencari && t.tampil
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: FilledButton(
                  onPressed: () => Navigator.push(
                    context,
                    AppRoute(
                      builder: (_) => OrderPage(talent: t, paket: pilihan.nama),
                    ),
                  ),
                  child: const Text('Pesan sekarang'),
                ),
              ),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          if (ServiceCover.isCustom(t.image)) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: ServiceCover(category: t.category, image: t.image),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!t.tampil) ...[
                    const Text(
                      'Jasa ini tidak tampil di katalog.',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF825600),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    t.bidang,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: AppColors.inkSoft,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          t.lokasi,
                          style: const TextStyle(color: AppColors.inkSoft),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.primary,
                        child: Text(
                          hurufAwal(t.nama),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          t.nama,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 16, color: AppColors.star),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          [
                            '${t.rating.toStringAsFixed(1)} / 5',
                            '${t.jumlahUlasan} ulasan',
                            if (t.jumlahOrder > 0) '${t.jumlahOrder} order',
                            '${t.days} hari kerja',
                          ].join(' | '),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.inkSoft,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    t.deskripsi,
                    style: const TextStyle(fontSize: 14, color: AppColors.ink),
                  ),
                  if (punyaPortfolio) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            _lihatPortfolio(context, t.portfolioUrl!),
                        icon: const Icon(Icons.link_rounded),
                        label: const Text('Lihat Portfolio'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Harga Paket',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          if (t.paketLayanan.length > 1)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final paket in t.paketLayanan)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: ChoicePill(
                        label: paket.nama,
                        selected: pilihan.nama == paket.nama,
                        onPressed: () => setState(() => _paket = paket.nama),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pilihan.nama,
                    style: const TextStyle(color: AppColors.inkSoft),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    key: ValueKey(pilihan.nama),
                    'Rp ${pilihan.harga}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Pilih paket yang sesuai kebutuhan proyekmu.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Ulasan pelanggan',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (store.isPencari && t.tampil && store.ulasanDimuat(t.id))
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => _editUlasan(t.id, review: ulasanku),
                icon: const Icon(Icons.rate_review_outlined),
                label: Text(ulasanku == null ? 'Tulis ulasan' : 'Ubah ulasan'),
              ),
            ),
          if (reviews.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                !t.tampil
                    ? 'Ulasan tidak ditampilkan selama jasa tidak tampil.'
                    : store.ulasanDimuat(t.id)
                    ? 'Belum ada ulasan'
                    : _memuat
                    ? 'Memuat ulasan...'
                    : 'Ulasan belum bisa dimuat.',
              ),
            ),
          if (t.tampil && !_memuat && !store.ulasanDimuat(t.id))
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _muat,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba lagi'),
              ),
            ),
          for (final review in reviews)
            Card(
              margin: const EdgeInsets.only(top: 16),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            store.namaUser(review.userId),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (store.isPencari && review.id == ulasanku?.id)
                          AppActionMenu(
                            options: const {
                              'edit': 'Edit ulasan',
                              'hapus': 'Hapus ulasan',
                            },
                            onSelected: (aksi) async {
                              if (aksi == 'edit') {
                                _editUlasan(t.id, review: review);
                              } else if (await konfirmasi(
                                    context,
                                    'Hapus ulasan?',
                                    'Ulasan ini akan dihapus.',
                                    aksi: 'Hapus',
                                  ) &&
                                  context.mounted) {
                                await jalankanAksi(
                                  context,
                                  () => store.hapusUlasan(review),
                                );
                              }
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        for (var i = 1; i <= 5; i++)
                          Icon(
                            i <= review.rating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: AppColors.star,
                            size: 20,
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(review.komentar),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

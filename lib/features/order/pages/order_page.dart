import '../../../app/app_route.dart';

import 'package:flutter/material.dart';

import '../../../core/models/talent.dart';
import '../../../core/data/demo_store.dart';
import '../../../core/data/talent_data.dart';
import '../../../core/utils/validators.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/demo_ui.dart';
import '../../../core/widgets/app_select.dart';
import '../../../core/widgets/ui_kit.dart';
import 'pembayaran_page.dart';
import 'riwayat_order_page.dart';

class OrderPage extends StatefulWidget {
  final Talent talent;
  final String? paket;

  const OrderPage({super.key, required this.talent, this.paket});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final _formKey = GlobalKey<FormState>();
  late String _paket = widget.paket ?? widget.talent.paketLayanan.first.nama;
  late String _paketId = paketDariNama(widget.talent, _paket)?.id ?? '';
  String _metode = 'bca';
  String _catatan = '';
  late String _namaPemesan = DemoStore.instance.pengguna?.nama ?? '';
  late String _emailPemesan = DemoStore.instance.pengguna?.email ?? '';
  String _whatsapp = '';
  bool _memuat = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      muatData(context, () => DemoStore.instance.segarkanJasa(_talent.id));
    });
  }

  /// Follows the chosen package when the provider renames it. When it is gone,
  /// selects the first one and tells the buyer.
  void _ikutiPaket(Talent talent) {
    final sama = talent.paketLayanan.where((p) => p.id == _paketId).firstOrNull;
    if (sama != null && _paketId.isNotEmpty) {
      _paket = sama.nama;
      return;
    }
    if (_paketId.isEmpty && talent.paketLayanan.any((p) => p.nama == _paket)) {
      return;
    }
    final hilang = _paket;
    _paket = talent.paketLayanan.first.nama;
    _paketId = talent.paketLayanan.first.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      pesanInfo(
        context,
        'Paket "$hilang" sudah tidak tersedia. Paket diganti ke "$_paket".',
      );
    });
  }

  /// The latest version of the service, because its price can change.
  Talent get _talent =>
      daftarTalent.where((t) => t.id == widget.talent.id).firstOrNull ??
      widget.talent;

  int get _harga => _talent.hargaPaket(_paket);
  int get _biayaLayanan => (_harga * 0.05).round();
  int get _total => _harga + _biayaLayanan;

  Future<void> _kirim() async {
    if (_memuat || !validasiForm(_formKey)) return;
    final store = DemoStore.instance;
    setState(() => _memuat = true);
    try {
      final order = await store.buatOrder(
        _talent,
        _paket,
        _catatan,
        _metode,
        buyerName: _namaPemesan,
        email: _emailPemesan,
        whatsapp: _whatsapp,
      );
      if (!mounted) return;
      await Navigator.push(
        context,
        AppRoute(builder: (_) => PembayaranPage(order: order)),
      );
      // When the session ended, this page is already closed.
      if (!mounted || store.pengguna == null) return;
      Navigator.pushReplacement(
        context,
        AppRoute(
          builder: (_) => const TarikSegarkan(child: RiwayatOrderPage()),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      pesanInfo(context, e.message);
      // The service may have changed, so show its current packages.
      if (store.pengguna != null) {
        await muatData(context, () => store.segarkanJasa(_talent.id));
      }
    } on StateError catch (e) {
      if (mounted) pesanInfo(context, e.message);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  Widget _baris(String label, String nilai, {bool tebal = false}) {
    final gaya = tebal ? const TextStyle(fontWeight: FontWeight.bold) : null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: gaya)),
          Text(nilai, key: ValueKey(nilai), style: gaya),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: DemoStore.instance,
    builder: (context, _) => _halaman(context),
  );

  Widget _halaman(BuildContext context) {
    final tema = Theme.of(context).textTheme;
    final talent = _talent;

    if (!DemoStore.instance.isPencari) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order')),
        body: const Center(child: Text('Hanya pencari bisa memesan jasa')),
      );
    }
    if (talent.paketLayanan.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order')),
        body: const Center(child: Text('Pilihan layanan belum tersedia')),
      );
    }
    _ikutiPaket(talent);
    return Scaffold(
      appBar: AppBar(title: const Text('Order')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text('Konfirmasi & Pesan Jasa', style: tema.headlineSmall),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ringkasan Pesanan', style: tema.titleMedium),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      CircleAvatar(
                        child: Text(hurufAwal(talent.nama)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Talent: ${talent.nama}'),
                            Text('Jasa: ${talent.bidang}'),
                            Text('Paket: $_paket'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _baris('Jasa Paket $_paket', 'Rp $_harga'),
                  _baris('Biaya Layanan Platform (5%)', 'Rp $_biayaLayanan'),
                  const Divider(),
                  _baris('Total Pembayaran', 'Rp $_total', tebal: true),
                  const SizedBox(height: 8),
                  Text(
                    'Estimasi selesai: ${talent.days} hari kerja setelah brief diterima',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Data Pemesan', style: tema.titleMedium),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: _namaPemesan,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap *',
                        hintText: 'Contoh: Dinda Rahayu',
                      ),
                      onChanged: (v) => _namaPemesan = v,
                      validator: (v) =>
                          Validators.teks(v, 'Nama lengkap', maks: 80),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: _emailPemesan,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Alamat Email *',
                        hintText: 'Contoh: dinda@email.com',
                      ),
                      onChanged: (v) => _emailPemesan = v,
                      validator: Validators.email,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Nomor WhatsApp *',
                        hintText: 'Contoh: 08123456789',
                      ),
                      onChanged: (v) => _whatsapp = v,
                      validator: (v) {
                        final batas = Validators.teks(
                          v,
                          'Nomor WhatsApp',
                          maks: 30,
                        );
                        if (batas != null) return batas;
                        if (!RegExp(r'^[+\d\s()-]*$').hasMatch(v!.trim())) {
                          return 'Format nomor WhatsApp tidak valid';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Text('Detail Pesanan', style: tema.titleMedium),
                    const SizedBox(height: 8),
                    const Text('Pilih Paket *'),
                    AppSelectField(
                      label: 'Paket layanan',
                      value: _paket,
                      options: {
                        for (final paket in talent.paketLayanan)
                          paket.nama: paket.nama,
                      },
                      onChanged: (value) => setState(() {
                        _paket = value;
                        _paketId = paketDariNama(talent, value)?.id ?? '';
                      }),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      onChanged: (v) => _catatan = v,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Brief Proyek / Catatan untuk Talent *',
                        hintText: 'Jelaskan tema, gaya yang diinginkan, dan referensi.',
                        alignLabelWithHint: true,
                      ),
                      validator: (v) =>
                          Validators.teks(v, 'Brief', min: 5, maks: 10000),
                    ),
                    const SizedBox(height: 24),
                    Text('Metode Pembayaran', style: tema.titleMedium),
                    RadioGroup<String>(
                      groupValue: _metode,
                      onChanged: (nilai) {
                        if (nilai != null) {
                          setState(() {
                            _metode = nilai;
                          });
                        }
                      },
                      child: const Column(
                        children: [
                          RadioListTile<String>(
                            value: 'bca',
                            title: Text('Transfer Bank BCA'),
                          ),
                          RadioListTile<String>(
                            value: 'gopay',
                            title: Text('GoPay'),
                          ),
                          RadioListTile<String>(
                            value: 'dana',
                            title: Text('DANA'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Total yang akan dibayar: Rp $_total',
                      style: tema.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _memuat ? null : _kirim,
                      child: _memuat
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Konfirmasi & Bayar Sekarang'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Kembali ke Halaman Jasa'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
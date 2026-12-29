import 'dart:async';

import 'package:flutter/material.dart';

import '../network/api_client.dart';
import '../theme/app_colors.dart';
import '../models/pesanan.dart';
import '../data/demo_store.dart';

const statusLabels = {
  'menunggu_pembayaran': 'Menunggu pembayaran',
  'dibayar': 'Dibayar',
  'dikirim': 'Selesai dikerjakan',
  'menunggu_admin': 'Menunggu admin',
  'selesai': 'Selesai',
  'direfund': 'Direfund',
  'dibatalkan': 'Dibatalkan',
};

/// Not an order status, only a result of the payment check.
const _labelPembayaran = {'pembayaran_ditutup': 'Pembayaran ditutup'};

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge({super.key, required this.status});
  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'selesai' => const Color(0xFF187449),
      'direfund' ||
      'dibatalkan' ||
      'pembayaran_ditutup' => const Color(0xFFAD3232),
      'dibayar' => AppColors.primary,
      'dikirim' => const Color(0xFF7442A6),
      _ => const Color(0xFF825600),
    };
    final icon = switch (status) {
      'selesai' => Icons.check_circle_outline_rounded,
      'direfund' => Icons.undo_rounded,
      'dibatalkan' || 'pembayaran_ditutup' => Icons.cancel_outlined,
      'dibayar' => Icons.verified_outlined,
      'dikirim' => Icons.task_alt_rounded,
      _ => Icons.schedule_rounded,
    };
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                statusLabels[status] ?? _labelPembayaran[status] ?? status,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

OverlayEntry? _pesanAktif;

/// Shows a message above everything, including open sheets and dialogs. A
/// SnackBar would be hidden behind them.
void pesanInfo(BuildContext context, String pesan) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay != null) tampilkanPesan(overlay, pesan);
}

void tampilkanPesan(OverlayState overlay, String pesan) {
  _tutupPesan(_pesanAktif);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Pesan(pesan: pesan, onSelesai: () => _tutupPesan(entry)),
  );
  _pesanAktif = entry;
  overlay.insert(entry);
}

void _tutupPesan(OverlayEntry? entry) {
  if (entry == null || _pesanAktif != entry) return;
  _pesanAktif = null;
  // OverlayEntry.mounted is false until the first build, so do not check it.
  entry.remove();
}

class _Pesan extends StatefulWidget {
  final String pesan;
  final VoidCallback onSelesai;
  const _Pesan({required this.pesan, required this.onSelesai});
  @override
  State<_Pesan> createState() => _PesanState();
}

class _PesanState extends State<_Pesan> {
  late final Timer _waktu = Timer(const Duration(seconds: 5), widget.onSelesai);

  @override
  void initState() {
    super.initState();
    _waktu;
  }

  @override
  void dispose() {
    _waktu.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned(
    left: 16,
    right: 16,
    // Keep the navigation bar and the main button of a page reachable.
    bottom: MediaQuery.viewInsetsOf(context).bottom > 0
        ? MediaQuery.viewInsetsOf(context).bottom + 16
        : MediaQuery.viewPaddingOf(context).bottom + 88,
    // Taps go through, so a message never blocks the button below it.
    child: IgnorePointer(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Semantics(
            liveRegion: true,
            child: Material(
              color: AppColors.ink,
              elevation: 6,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                child: Text(
                  widget.pesan,
                  style: const TextStyle(color: Colors.white, height: 1.4),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Blocks taps while an action runs, and shows progress when it takes longer.
class _Proses extends StatefulWidget {
  final bool terlihat;
  const _Proses({required this.terlihat});
  @override
  State<_Proses> createState() => _ProsesState();
}

class _ProsesState extends State<_Proses> {
  late final Timer _waktu;
  bool _lama = false;

  @override
  void initState() {
    super.initState();
    _waktu = Timer(const Duration(milliseconds: 500), () {
      if (widget.terlihat) setState(() => _lama = true);
    });
  }

  @override
  void dispose() {
    _waktu.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      ModalBarrier(
        dismissible: false,
        color: _lama ? Colors.black26 : Colors.transparent,
      ),
      if (_lama)
        const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(semanticsLabel: 'Memproses'),
            ),
          ),
        ),
    ],
  );
}

bool _aksiBerjalan = false;

/// Runs one user action at a time. A second tap is ignored until it finishes.
/// Returns false when it failed or when the session ended meanwhile, because
/// the page that started it is then already closed. Pages with their own
/// progress indicator can turn off [indikator].
Future<bool> jalankanAksi(
  BuildContext context,
  FutureOr<void> Function() aksi, {
  bool indikator = true,
}) async {
  if (_aksiBerjalan) return false;
  _aksiBerjalan = true;
  final store = DemoStore.instance;
  final masuk = store.pengguna != null;
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  final proses = OverlayEntry(builder: (_) => _Proses(terlihat: indikator));
  overlay?.insert(proses);
  String? masalah;
  try {
    await aksi();
  } on ApiException catch (e) {
    masalah = e.message;
  } on StateError catch (e) {
    masalah = e.message;
  } catch (e, stack) {
    FlutterError.reportError(FlutterErrorDetails(exception: e, stack: stack));
    masalah = 'Terjadi kesalahan. Coba lagi.';
  } finally {
    _aksiBerjalan = false;
    if (overlay != null) proses.remove();
  }
  // Show the problem even when the user already left the page.
  if (masalah != null && overlay != null && overlay.mounted) {
    tampilkanPesan(overlay, masalah);
  }
  return masalah == null && (!masuk || store.pengguna != null);
}

/// Loads data without blocking the page.
Future<void> muatData(
  BuildContext context,
  Future<void> Function() muat,
) async {
  try {
    await muat();
  } on ApiException catch (e) {
    if (context.mounted) pesanInfo(context, e.message);
  }
}

/// Reloads all data when the user pulls the page down.
class TarikSegarkan extends StatelessWidget {
  final Widget child;
  const TarikSegarkan({super.key, required this.child});

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    color: AppColors.primary,
    backgroundColor: Colors.white,
    onRefresh: () => muatData(context, DemoStore.instance.segarkan),
    child: child,
  );
}

/// Validates a form and scrolls to the first field that needs attention.
bool validasiForm(GlobalKey<FormState> form) {
  final salah = form.currentState!.validateGranularly();
  if (salah.isEmpty) return true;
  double posisi(FormFieldState<Object?> field) =>
      (field.context.findRenderObject()! as RenderBox)
          .localToGlobal(Offset.zero)
          .dy;
  final pertama = salah.reduce((a, b) => posisi(a) <= posisi(b) ? a : b);
  Scrollable.ensureVisible(
    pertama.context,
    alignment: 0.2,
    duration: const Duration(milliseconds: 200),
  );
  return false;
}

Future<bool> konfirmasi(
  BuildContext context,
  String judul,
  String pesan, {
  String aksi = 'Lanjutkan',
}) async {
  return await showDialog<bool>(
        animationStyle: AnimationStyle.noAnimation,
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(judul),
          content: Text(pesan),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(aksi),
            ),
          ],
        ),
      ) ??
      false;
}

Future<String?> mintaTeks(
  BuildContext context,
  String judul, {
  bool wajib = false,
  int minPanjang = 0,
  int maksPanjang = 4000,
  String nilaiAwal = '',
}) {
  var nilai = nilaiAwal;
  final form = GlobalKey<FormState>();
  return showDialog<String>(
    animationStyle: AnimationStyle.noAnimation,
    context: context,
    builder: (ctx) => AlertDialog(
      scrollable: true,
      title: Text(judul),
      content: Form(
        key: form,
        child: TextFormField(
          initialValue: nilaiAwal,
          maxLines: 3,
          onChanged: (v) => nilai = v,
          validator: (v) {
            final teks = (v ?? '').trim();
            if (wajib && teks.isEmpty) return 'Kolom ini wajib diisi';
            if (minPanjang > 0 && teks.length < minPanjang) {
              return 'Minimal $minPanjang karakter';
            }
            if (teks.length > maksPanjang) {
              return 'Maksimal $maksPanjang karakter';
            }
            return null;
          },
          decoration: const InputDecoration(labelText: 'Catatan'),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            if (form.currentState!.validate()) Navigator.pop(ctx, nilai);
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
}

Future<void> lihatStatusPembayaran(BuildContext context, Pesanan order) async {
  var status = order.status;
  final berhasil = await jalankanAksi(
    context,
    () async => status = await DemoStore.instance.cekPembayaran(order),
  );
  if (!berhasil || !context.mounted) return;
  final diterima = status == 'dibayar';
  await showDialog<void>(
    animationStyle: AnimationStyle.noAnimation,
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      constraints: const BoxConstraints(maxWidth: 520),
      scrollable: true,
      title: const Text('Status pembayaran'),
      content: SizedBox(
        width: 472,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusBadge(status: status),
            const SizedBox(height: 20),
            Text(
              diterima
                  ? 'Pembayaran sudah diterima.'
                  : status == 'menunggu_pembayaran'
                  ? 'Pembayaran belum diterima. Silakan lanjutkan pembayaran.'
                  : status == 'pembayaran_ditutup'
                  ? 'Pembayaran Midtrans ditolak atau kedaluwarsa. Batalkan pesanan ini, lalu buat pesanan baru.'
                  : 'Status pembayaran telah diperbarui.',
              style: const TextStyle(height: 1.5),
            ),
            const SizedBox(height: 16),
            Text(
              order.namaJasa,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Total: Rp ${order.total}'),
          ],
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
part of 'demo_store.dart';

/// The server reads a note such as "Link: https://..." as an unknown URL type
/// and rejects it. A leading dash keeps it plain text.
String _catatanHasil(String hasil) {
  final teks = hasil.trim();
  final sepertiUrl = RegExp(r'^[a-z][a-z\d+.-]*:', caseSensitive: false);
  final web = RegExp(r'^https?://\S+$', caseSensitive: false);
  return sepertiUrl.hasMatch(teks) && !web.hasMatch(teks) ? '- $teks' : teks;
}

extension DemoStorePesanan on DemoStore {
  Future<String> cekPembayaran(Pesanan order) async {
    if (!isAdmin &&
        order.buyerId != _pengguna?.id &&
        order.sellerId != _pengguna?.id) {
      throw StateError('Pesanan bukan milik akun ini');
    }
    String? midtrans;
    // The server lets only a pencari ask Midtrans for the status.
    if (isPencari &&
        order.buyerId == _pengguna?.id &&
        order.status == 'menunggu_pembayaran') {
      try {
        final hasil = await _api.post(
          '/payments/orders/${Uri.encodeComponent(order.id)}/sync',
        );
        if (hasil is Map) midtrans = hasil['paymentStatus'] as String?;
      } on ApiException catch (e) {
        if (e.status != 404) rethrow;
      }
    }
    final res = await _api.get('/orders/${Uri.encodeComponent(order.id)}');
    if (res is Map) {
      order.updateFrom(Pesanan.fromJson(Map<String, dynamic>.from(res)));
      await _muatSetelahSimpan(_segarkanProfil);
      refresh();
    }
    if ([
      'dibayar',
      'dikirim',
      'menunggu_admin',
      'selesai',
    ].contains(order.status)) {
      return 'dibayar';
    }
    if (order.status == 'menunggu_pembayaran' &&
        ['deny', 'expire', 'cancel', 'failure'].contains(midtrans)) {
      return 'pembayaran_ditutup';
    }
    return order.status;
  }

  Future<Pesanan> buatOrder(
    Talent talent,
    String paket,
    String catatan,
    String metode, {
    String? buyerName,
    String? email,
    String? whatsapp,
  }) async {
    if (!isPencari || talent.ownerId == _pengguna?.id) {
      throw StateError('Hanya pencari bisa memesan jasa penyedia lain');
    }
    final current = daftarTalent.where((t) => t.id == talent.id).firstOrNull;
    if (current == null || !current.tampil) {
      throw StateError('Jasa sedang tidak tersedia');
    }
    final chosen = paketDariNama(current, paket);
    if (chosen == null || chosen.id.isEmpty) {
      throw StateError('Pilihan layanan tidak tersedia');
    }
    final res = await _api.post('/orders', {
      'serviceId': current.id,
      'packageId': chosen.id,
      'brief': catatan.trim(),
      'paymentMethod': metode.toLowerCase(),
      if (buyerName != null && buyerName.trim().isNotEmpty)
        'buyerName': buyerName.trim(),
      if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
      if (whatsapp != null && whatsapp.trim().isNotEmpty)
        'whatsapp': whatsapp.trim(),
    });
    final order = Pesanan.fromJson(Map<String, dynamic>.from(res as Map));
    orders.insert(0, order);
    refresh();
    return order;
  }

  Future<Pesanan> bayar(Pesanan order, {bool berhasil = true}) async {
    if (order.buyerId != _pengguna?.id ||
        order.status != 'menunggu_pembayaran') {
      throw StateError('Pesanan tidak bisa dibayar');
    }
    final res = await _api.post(
      '/orders/${Uri.encodeComponent(order.id)}/payment',
      {'success': berhasil},
    );
    if (res is Map) {
      order.updateFrom(Pesanan.fromJson(Map<String, dynamic>.from(res)));
    }
    await _muatSetelahSimpan(_segarkanProfil);
    refresh();
    return order;
  }

  Future<void> mulaiMidtrans(Pesanan order) async {
    if (order.buyerId != _pengguna?.id ||
        order.status != 'menunggu_pembayaran') {
      throw StateError('Pesanan tidak bisa dibayar');
    }
    final res = await _api.post(
      '/payments/orders/${Uri.encodeComponent(order.id)}/checkout',
    );
    final url = res is Map ? res['redirectUrl'] as String? : null;
    if (url == null || url.isEmpty) {
      throw const ApiException('Tautan pembayaran Midtrans tidak tersedia.');
    }
    await bukaUrl(url);
  }

  Future<void> batalkan(Pesanan order) async {
    if (order.buyerId != _pengguna?.id ||
        order.status != 'menunggu_pembayaran') {
      throw StateError('Pesanan tidak bisa dibatalkan');
    }
    final res = await _api.post(
      '/orders/${Uri.encodeComponent(order.id)}/cancel',
    );
    if (res is Map) {
      order.updateFrom(Pesanan.fromJson(Map<String, dynamic>.from(res)));
    }
    refresh();
  }

  Future<void> kirimHasil(Pesanan order, String hasil) async {
    if (order.sellerId != _pengguna?.id || order.status != 'dibayar') {
      throw StateError('Pesanan tidak bisa diselesaikan');
    }
    final res = await _api.post(
      '/orders/${Uri.encodeComponent(order.id)}/delivery',
      {'resultUrl': _catatanHasil(hasil)},
    );
    if (res is Map) {
      order.updateFrom(Pesanan.fromJson(Map<String, dynamic>.from(res)));
    }
    refresh();
  }

  Future<void> keputusanBuyer(
    Pesanan order,
    bool diterima,
    String alasan,
  ) async {
    if (order.buyerId != _pengguna?.id || order.status != 'dikirim') {
      throw StateError('Pesanan belum selesai dikerjakan');
    }
    if (!diterima && alasan.trim().length < 3) {
      throw StateError('Alasan komplain minimal 3 karakter');
    }
    final res = await _api.post(
      '/orders/${Uri.encodeComponent(order.id)}/decision',
      {
        'accepted': diterima,
        if (!diterima) 'complaint': alasan.trim(),
      },
    );
    if (res is Map) {
      order.updateFrom(Pesanan.fromJson(Map<String, dynamic>.from(res)));
    }
    refresh();
  }

  Future<void> hapusOrder(Pesanan order) async {
    if (order.buyerId != _pengguna?.id || !order.sudahAkhir) {
      throw StateError('Pesanan belum boleh dihapus');
    }
    await _api.delete('/orders/${Uri.encodeComponent(order.id)}/history');
    order.disembunyikanBuyer = true;
    refresh();
  }

  Future<void> putuskanOrder(Pesanan order, bool approve) async {
    if (!isAdmin || order.status != 'menunggu_admin') {
      throw StateError('Hanya admin bisa memutuskan pesanan ini');
    }
    final res = await _api.post(
      '/admin/orders/${Uri.encodeComponent(order.id)}/review',
      {'approve': approve},
    );
    if (res is Map) {
      order.updateFrom(Pesanan.fromJson(Map<String, dynamic>.from(res)));
    }
    await _muatSetelahSimpan(muat);
    refresh();
  }
}

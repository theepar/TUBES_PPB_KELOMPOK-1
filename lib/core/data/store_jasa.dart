part of 'demo_store.dart';

extension DemoStoreJasa on DemoStore {
  Future<void> simpanTalent(Talent talent, {bool baru = false}) async {
    if (!isPenyedia || talent.ownerId != _pengguna?.id) {
      throw StateError('Hanya penyedia pemilik jasa yang bisa menyimpan');
    }
    if (talent.paketLayanan.isEmpty ||
        talent.paketLayanan.any((p) => p.nama.trim().isEmpty || p.harga <= 0)) {
      throw StateError(
        'Tambahkan minimal satu pilihan layanan dengan harga yang valid',
      );
    }
    final names = talent.paketLayanan
        .map((p) => p.nama.trim().toLowerCase())
        .toSet();
    if (names.length != talent.paketLayanan.length) {
      throw StateError('Nama pilihan layanan tidak boleh sama');
    }
    final body = <String, dynamic>{
      'title': talent.bidang.trim(),
      'category': talent.category,
      'description': talent.deskripsi.trim(),
      'days': talent.days,
      'portfolioUrl': talent.portfolioUrl?.trim() ?? '',
      if (talent.image.isNotEmpty) 'image': talent.image,
      'packages': [
        for (final p in talent.paketLayanan)
          {
            if (p.id.isNotEmpty) 'id': p.id,
            'name': p.nama.trim(),
            if (p.description.isNotEmpty) 'description': p.description,
            'price': p.harga,
          },
      ],
    };
    final res = baru || talent.id.isEmpty
        ? await _api.post('/services', body)
        : await _api.patch(
            '/services/${Uri.encodeComponent(talent.id)}',
            body,
          );
    final saved = Talent.fromJson(Map<String, dynamic>.from(res as Map));
    final i = daftarTalent.indexWhere((t) => t.id == saved.id);
    if (i < 0) {
      daftarTalent.add(saved);
    } else {
      daftarTalent[i] = saved;
    }
    await _segarkanStatistik();
    refresh();
  }

  Future<void> hapusTalent(Talent talent) async {
    if (!isPenyedia || talent.ownerId != _pengguna?.id) {
      throw StateError('Hanya pemilik jasa yang bisa menghapus');
    }
    await _api.delete('/services/${Uri.encodeComponent(talent.id)}');
    daftarTalent.removeWhere((t) => t.id == talent.id);
    reviews.removeWhere((r) => r.talentId == talent.id);
    _favorites.remove(talent.id);
    _recentIds.remove(talent.id);
    await _segarkanStatistik();
    refresh();
  }
}

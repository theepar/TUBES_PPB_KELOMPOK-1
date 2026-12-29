part of 'demo_store.dart';

/// Default covers, the same as on the web app.
const gambarKategori = {
  'desain': '/assets/images/sora-branding.webp',
  'koding': '/assets/images/studio-website.webp',
  'video': '/assets/images/cerita-video.webp',
  'konten': '/assets/images/ruang-kata.webp',
  'foto': '/assets/images/nusa-social.webp',
};

extension DemoStoreJasa on DemoStore {
  Future<void> simpanTalent(Talent talent, {bool baru = false}) async {
    if (!isPenyedia || talent.ownerId != _pengguna?.id) {
      throw StateError('Hanya penyedia pemilik jasa yang bisa menyimpan');
    }
    if (talent.bidang.trim().isEmpty || talent.deskripsi.trim().isEmpty) {
      throw StateError('Nama jasa dan deskripsi wajib diisi');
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
    if (!baru && talent.id.isNotEmpty) {
      final existingIndex = daftarTalent.indexWhere((t) => t.id == talent.id);
      if (existingIndex >= 0 &&
          daftarTalent[existingIndex].ownerId != _pengguna?.id) {
        throw StateError('Jasa bukan milik Anda');
      }
    }
    // A default cover follows the category. An uploaded image stays as it is.
    final gambar =
        talent.image.isEmpty || gambarKategori.containsValue(talent.image)
        ? gambarKategori[talent.category] ?? ''
        : talent.image;
    final body = <String, dynamic>{
      'title': talent.bidang.trim(),
      'category': talent.category,
      'description': talent.deskripsi.trim(),
      'days': talent.days,
      'portfolioUrl': talent.portfolioUrl?.trim() ?? '',
      if (gambar.isNotEmpty) 'image': gambar,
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
    final resMap = Map<String, dynamic>.from(res as Map);
    final parsed = Talent.fromJson(resMap);
    final ownerMap = resMap['owner'];
    final hasOwnerName =
        ownerMap is Map && '${ownerMap['name'] ?? ''}'.trim().isNotEmpty;
    final saved = parsed.copyWith(
      nama: hasOwnerName ? parsed.nama : (_pengguna?.nama ?? talent.nama),
      lokasi: parsed.lokasi.isNotEmpty
          ? parsed.lokasi
          : (_pengguna?.lokasi ?? talent.lokasi),
    );
    final i = daftarTalent.indexWhere((t) => t.id == saved.id);
    if (i < 0) {
      daftarTalent.add(saved);
    } else {
      daftarTalent[i] = saved;
    }
    await _muatSetelahSimpan(_segarkanStatistik);
    refresh();
  }

  Future<void> hapusTalent(Talent talent) async {
    if (!isPenyedia || talent.ownerId != _pengguna?.id) {
      throw StateError('Hanya pemilik jasa yang bisa menghapus');
    }
    if (talent.id.isEmpty) {
      throw StateError('ID jasa tidak valid');
    }
    await _api.delete('/services/${Uri.encodeComponent(talent.id)}');
    daftarTalent.removeWhere((t) => t.id == talent.id);
    reviews.removeWhere((r) => r.talentId == talent.id);
    _favorites.remove(talent.id);
    _recentIds.remove(talent.id);
    await _muatSetelahSimpan(_segarkanStatistik);
    refresh();
  }
}

part of 'demo_store.dart';

extension DemoStoreKatalog on DemoStore {
  Future<void> toggleFavorit(String id) async {
    if (_pengguna == null) return;
    final encoded = Uri.encodeComponent(id);
    if (_favorites.contains(id)) {
      await _api.delete('/users/me/favorites/$encoded');
      _favorites.remove(id);
    } else {
      await _api.put('/users/me/favorites/$encoded');
      _favorites.add(id);
    }
    refresh();
  }

  Future<void> catatDilihat(String id) async {
    if (_pengguna == null || isAdmin) return;
    _recentIds.remove(id);
    _recentIds.insert(0, id);
    if (_recentIds.length > 12) _recentIds.removeLast();
    try {
      await _api.post('/users/me/recent/${Uri.encodeComponent(id)}');
    } catch (_) {
      // Abaikan kegagalan pelacakan riwayat lihat agar detail jasa tetap terbuka.
    }
    refresh();
  }

  Future<void> moderasiJasa(Talent talent, {bool hapus = false}) async {
    if (!isAdmin) throw StateError('Hanya admin dapat mengelola postingan');
    final encoded = Uri.encodeComponent(talent.id);
    if (hapus) {
      await _api.delete('/admin/services/$encoded');
    } else {
      final res = await _api.patch('/admin/services/$encoded/moderation', {
        'hidden': !talent.disembunyikan,
      });
      final i = daftarTalent.indexWhere((t) => t.id == talent.id);
      final hidden = res is Map ? res['hidden'] : null;
      if (i >= 0 && hidden is bool) {
        daftarTalent[i] = daftarTalent[i].copyWith(
          disembunyikan: hidden,
          tampil: !hidden,
        );
      }
    }
    if (hapus) daftarTalent.removeWhere((t) => t.id == talent.id);
    await _muatSetelahSimpan(muat);
    refresh();
  }
}

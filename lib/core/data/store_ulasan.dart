part of 'demo_store.dart';

extension DemoStoreUlasan on DemoStore {
  Future<void> simpanUlasan(
    String talentId,
    int rating,
    String komentar, {
    String? id,
  }) async {
    if (!isPencari || rating < 1 || rating > 5 || komentar.trim().isEmpty) {
      throw StateError('Isi bintang dan komentar');
    }
    final body = {'rating': rating, 'comment': komentar.trim()};
    final Object? res;
    if (id == null) {
      res = await _api.post(
        '/services/${Uri.encodeComponent(talentId)}/reviews',
        body,
      );
    } else {
      try {
        res = await _api.patch('/reviews/${Uri.encodeComponent(id)}', body);
      } on ApiException catch (e) {
        // The review was already deleted on another device.
        if (e.status == 404) reviews.removeWhere((r) => r.id == id);
        refresh();
        rethrow;
      }
    }
    _nomorUlasan(talentId);
    if (res is Map && res['id'] != null) {
      final ulasan = Ulasan.fromJson(Map<String, dynamic>.from(res));
      reviews
        ..removeWhere((r) => r.id == ulasan.id)
        ..insert(0, ulasan);
    }
    await _muatSetelahSimpan(() => muatDetail(talentId));
  }

  Future<void> hapusUlasan(Ulasan review) async {
    if (review.userId != _pengguna?.id) {
      throw StateError('Ulasan bukan milik Anda');
    }
    try {
      await _api.delete('/reviews/${Uri.encodeComponent(review.id)}');
    } on ApiException catch (e) {
      // Already deleted on another device, which is what the user wants.
      if (e.status != 404) rethrow;
    }
    _nomorUlasan(review.talentId);
    reviews.removeWhere((r) => r.id == review.id);
    await _muatSetelahSimpan(() => muatDetail(review.talentId));
    refresh();
  }
}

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
    if (id == null) {
      await _api.post(
        '/services/${Uri.encodeComponent(talentId)}/reviews',
        body,
      );
    } else {
      await _api.patch('/reviews/${Uri.encodeComponent(id)}', body);
    }
    await Future.wait([
      muatUlasan(talentId),
      _segarkanJasa(talentId),
    ]);
    refresh();
  }

  Future<void> hapusUlasan(Ulasan review) async {
    if (review.userId != _pengguna?.id) {
      throw StateError('Ulasan bukan milik Anda');
    }
    await _api.delete('/reviews/${Uri.encodeComponent(review.id)}');
    await Future.wait([
      muatUlasan(review.talentId),
      _segarkanJasa(review.talentId),
    ]);
    refresh();
  }
}

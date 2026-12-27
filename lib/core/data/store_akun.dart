part of 'demo_store.dart';

extension DemoStoreAkun on DemoStore {
  Future<void> daftarPenyedia(
    String keahlian,
    String pengalaman,
    String lokasi,
  ) async {
    if (!isPencari) {
      throw StateError('Pendaftaran penyedia hanya untuk akun pencari');
    }
    if (keahlian.trim().isEmpty ||
        pengalaman.trim().isEmpty ||
        lokasi.trim().isEmpty) {
      throw StateError('Lengkapi data keahlian dan lokasi');
    }
    final res = await _api.post('/users/me/provider', {
      'skills': keahlian.trim(),
      'experience': pengalaman.trim(),
      'location': lokasi.trim(),
    });
    final data = Map<String, dynamic>.from(res as Map);
    final warna = _pengguna != null ? _warnaAvatar[_pengguna!.id] : null;
    final baru = Pengguna.fromJson(data);
    _pengguna = warna == null ? baru : baru.copyWith(warnaAvatar: warna);
    await muat();
  }

  Future<void> ubahAkun(
    Pengguna user, {
    String? nama,
    String? lokasi,
    String? role,
    String? status,
  }) async {
    if (!isAdmin || user.id == _pengguna?.id || user.role == 'admin') {
      throw StateError('Akun ini tidak bisa diubah');
    }
    final body = <String, dynamic>{
      if (nama != null) 'name': nama.trim(),
      if (lokasi != null) 'location': lokasi.trim(),
      'role': ?role,
      'status': ?status,
    };
    await _api.patch('/admin/users/${Uri.encodeComponent(user.id)}', body);
    await muat();
  }

  Future<void> tambahAkun(
    String nama,
    String email,
    String password,
    String lokasi,
    String role,
  ) async {
    if (!isAdmin) throw StateError('Hanya admin dapat menambah akun');
    await _api.post('/admin/users', {
      'name': nama.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'location': lokasi.trim(),
      'role': role,
      'status': 'aktif',
      'balance': 500000,
    });
    await muat();
  }

  Future<void> hapusAkun(Pengguna user) async {
    if (!isAdmin || user.id == _pengguna?.id || user.role == 'admin') {
      throw StateError('Akun ini tidak bisa dihapus');
    }
    await _api.delete('/admin/users/${Uri.encodeComponent(user.id)}');
    await muat();
  }

  Future<void> hapusAkunSendiri() async {
    if (_pengguna == null || isAdmin) {
      throw StateError('Akun ini tidak bisa dihapus');
    }
    await _api.delete('/users/me', body: {'confirmation': 'HAPUS'});
    _kosongkan();
    refresh();
  }
}

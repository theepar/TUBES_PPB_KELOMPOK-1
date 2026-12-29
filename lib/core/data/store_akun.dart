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
      throw StateError('Lengkapi data keahlian, pengalaman, dan lokasi');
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
    await _muatSetelahSimpan(muat);
    refresh();
  }

  Future<void> ubahAkun(
    Pengguna user, {
    String? nama,
    String? lokasi,
    String? role,
    String? status,
  }) async {
    if (!isAdmin ||
        user.id.isEmpty ||
        user.id == _pengguna?.id ||
        user.role == 'admin') {
      throw StateError('Akun ini tidak bisa diubah');
    }
    if (role != null && !['pencari', 'penyedia'].contains(role)) {
      throw StateError('Role tidak valid');
    }
    if (status != null && !['aktif', 'diblokir'].contains(status)) {
      throw StateError('Status tidak valid');
    }
    if ((nama != null && nama.trim().isEmpty) ||
        (lokasi != null && lokasi.trim().isEmpty)) {
      throw StateError('Nama dan lokasi wajib diisi');
    }
    final body = <String, dynamic>{
      if (nama != null) 'name': nama.trim(),
      if (lokasi != null) 'location': lokasi.trim(),
      'role': ?role,
      'status': ?status,
    };
    if (body.isEmpty) return;
    final res = await _api.patch(
      '/admin/users/${Uri.encodeComponent(user.id)}',
      body,
    );
    if (res is Map) {
      _catatPengguna(Pengguna.fromJson(Map<String, dynamic>.from(res)));
    }
    await _muatSetelahSimpan(muat);
    refresh();
  }

  Future<void> tambahAkun(
    String nama,
    String email,
    String password,
    String lokasi,
    String role,
  ) async {
    if (!isAdmin) throw StateError('Hanya admin dapat menambah akun');
    final emailBersih = email.trim().toLowerCase();
    if (nama.trim().isEmpty || lokasi.trim().isEmpty) {
      throw StateError('Nama dan lokasi wajib diisi');
    }
    if (!Validators.emailValid(emailBersih)) {
      throw StateError('Isi email yang valid');
    }
    if (password.length < 6) throw StateError('Password minimal 6 karakter');
    if (!['pencari', 'penyedia'].contains(role)) {
      throw StateError('Role tidak valid');
    }
    final res = await _api.post('/admin/users', {
      'name': nama.trim(),
      'email': emailBersih,
      'password': password,
      'location': lokasi.trim(),
      'role': role,
      'status': 'aktif',
      'balance': 500000,
    });
    if (res is Map) {
      _catatPengguna(Pengguna.fromJson(Map<String, dynamic>.from(res)));
    }
    await _muatSetelahSimpan(muat);
    refresh();
  }

  Future<void> hapusAkun(Pengguna user) async {
    if (!isAdmin ||
        user.id.isEmpty ||
        user.id == _pengguna?.id ||
        user.role == 'admin') {
      throw StateError('Akun ini tidak bisa dihapus');
    }
    await _api.delete('/admin/users/${Uri.encodeComponent(user.id)}');
    users.removeWhere((u) => u.id == user.id);
    await _muatSetelahSimpan(muat);
    refresh();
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

part of 'demo_store.dart';

extension DemoStoreSesi on DemoStore {
  Future<void> login(String email, String password) async {
    final res = await _api.post('/auth/login', {
      'email': email.trim(),
      'password': password,
    });
    final data = Map<String, dynamic>.from(res as Map);
    final token = data['token'] as String?;
    if (token == null || token.isEmpty) {
      throw const ApiException('Token login tidak diterima dari server.');
    }
    await _startSession(token, data);
  }

  Future<void> loginDemo(String role) async {
    const emailMap = {
      'pencari': 'dinda@example.com',
      'penyedia': 'rizky@example.com',
      'admin': 'admin@example.com',
    };
    final email = emailMap[role];
    if (email == null) {
      throw StateError('Akun demo tidak tersedia');
    }
    await login(email, 'demo123');
  }

  Future<void> register(
    String nama,
    String email,
    String password,
    String lokasi,
  ) async {
    final res = await _api.post('/auth/register', {
      'name': nama.trim(),
      'email': email.trim(),
      'password': password,
      'location': lokasi.trim(),
    });
    final data = Map<String, dynamic>.from(res as Map);
    final token = data['token'] as String?;
    if (token == null || token.isEmpty) {
      throw const ApiException('Token registrasi tidak diterima dari server.');
    }
    await _startSession(token, data);
  }

  Future<void> _startSession(String token, Map<String, dynamic> data) async {
    _api.simpanToken(token);
    try {
      _pengguna = Pengguna.fromJson(data);
      await muat();
    } catch (_) {
      _kosongkan();
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      if (_api.punyaToken) {
        await _api.post('/auth/logout');
      }
    } catch (_) {
      // Tetap bersihkan sesi lokal walau token sudah kedaluwarsa/dicabut.
    } finally {
      _kosongkan();
      refresh();
    }
  }

  Future<void> editProfil(String nama, String lokasi, int warna) async {
    if (_pengguna == null) return;
    _warnaAvatar[_pengguna!.id] = warna;
    final res = await _api.patch('/users/me', {
      'name': nama.trim(),
      'location': lokasi.trim(),
    });
    final data = Map<String, dynamic>.from(res as Map);
    _pengguna = Pengguna.fromJson(data).copyWith(warnaAvatar: warna);
    _catatPengguna(_pengguna!);
    for (var j = 0; j < daftarTalent.length; j++) {
      if (daftarTalent[j].ownerId == _pengguna!.id) {
        daftarTalent[j] = daftarTalent[j].copyWith(
          nama: _pengguna!.nama,
          lokasi: _pengguna!.lokasi,
        );
      }
    }
    refresh();
  }
}

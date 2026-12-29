import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../location/province.dart';
import '../models/paket_jasa.dart';
import '../models/pengguna.dart';
import '../models/pesanan.dart';
import '../models/statistik_penyedia.dart';
import '../models/talent.dart';
import '../models/ulasan.dart';
import '../network/api_client.dart';
import '../utils/validators.dart';
import 'talent_data.dart';

part 'store_akun.dart';
part 'store_jasa.dart';
part 'store_katalog.dart';
part 'store_pesanan.dart';
part 'store_sesi.dart';
part 'store_statistik.dart';
part 'store_ulasan.dart';

class DemoStore extends ChangeNotifier {
  static final instance = DemoStore._();

  DemoStore._() {
    _api.onSesiBerakhir = () {
      if (_pengguna == null) return;
      final keluar = _sedangKeluar;
      _kosongkan();
      refresh();
      if (!keluar) onSesiBerakhir?.call();
    };
  }

  /// Lets the app return to the login page when the session is revoked.
  VoidCallback? onSesiBerakhir;

  bool _sedangKeluar = false;

  final _api = ApiClient.instance;

  final users = <Pengguna>[];

  final orders = <Pesanan>[];

  final reviews = <Ulasan>[];

  final aktivitasKeamanan = <String>[];

  final _favorites = <String>{};

  final _recentIds = <String>[];

  final _warnaAvatar = <String, int>{};

  /// Names of people in orders and reviews. These are not managed accounts.
  final _namaOrang = <String, String>{};

  /// Counts review loads and saves per service, so a late answer is ignored.
  final _urutanUlasan = <String, int>{};

  final _ulasanDimuat = <String>{};

  Future<void>? _penyegaran;

  /// Numbers of the last started and the last applied load.
  int _muatDimulai = 0, _muatDipakai = 0;

  DateTime? _terakhirMuat;

  Pengguna? _pengguna;

  StatistikPenyedia _statistik = const StatistikPenyedia();

  bool midtransEnabled = true;

  bool demoPaymentEnabled = true;

  Pengguna? get pengguna => _pengguna;

  bool get isAdmin => _pengguna?.role == 'admin';

  bool get isPenyedia => _pengguna?.role == 'penyedia';

  bool get isPencari => _pengguna?.role == 'pencari';

  Set<String> get favorit => Set.unmodifiable(_favorites);

  List<String> get riwayatDilihat => List.unmodifiable(_recentIds);

  String namaUser(String id) =>
      users.where((u) => u.id == id).firstOrNull?.nama ??
      _namaOrang[id] ??
      'Pengguna';

  String _province = allProvinces;
  String get province => _province;

  void filterProvince(String value) {
    if (value != allProvinces && provinceOf(value) != value) {
      throw ArgumentError.value(value);
    }
    _province = value;
    refresh();
  }

  void refresh() => notifyListeners();

  /// Reloads everything, for example after a pull down. Calls made while a
  /// reload is running share it.
  Future<void> segarkan() {
    final berjalan = _penyegaran;
    if (berjalan != null) return berjalan;
    late final Future<void> baru;
    baru = _muatTerbaru().whenComplete(() {
      if (identical(_penyegaran, baru)) _penyegaran = null;
    });
    return _penyegaran = baru;
  }

  Future<void> _muatTerbaru() async {
    final id = _pengguna?.id;
    // A write during the load makes the result outdated, so load again.
    for (var i = 0; i < 3 && id != null && _pengguna?.id == id; i++) {
      final awal = _api.mutasi;
      await _segarkanProfil();
      if (awal == _api.mutasi && await muat(versi: awal)) return;
    }
  }

  /// Reloads quietly when a tab opens or the app returns to the foreground.
  /// Data that is only a few seconds old is kept.
  Future<void> segarkanOtomatis() async {
    final terakhir = _terakhirMuat;
    if (terakhir != null &&
        DateTime.now().difference(terakhir) < const Duration(seconds: 8)) {
      return;
    }
    await _muatSetelahSimpan(segarkan);
  }

  /// Starts a sleeping server while the user is still on the login page.
  void bangunkanServer() => _api.bangunkanServer();

  /// Runs a reload that may fail quietly. After a write the change is already
  /// saved, so a failed reload must not be reported as a failed action.
  Future<void> _muatSetelahSimpan(Future<void> Function() muatUlang) async {
    try {
      await muatUlang();
    } on ApiException catch (e) {
      _terakhirMuat = null;
      debugPrint('Reload failed: ${e.code} ${e.status}');
    }
  }

  void _catatPengguna(Pengguna user) {
    final warna = _warnaAvatar[user.id];
    final i = users.indexWhere((u) => u.id == user.id);
    final baru = warna == null ? user : user.copyWith(warnaAvatar: warna);
    if (i < 0) {
      users.add(baru);
    } else {
      users[i] = baru;
    }
  }

  void _catatDariJson(Object? json) {
    if (json is! Map) return;
    final id = '${json['id'] ?? ''}', nama = '${json['name'] ?? ''}'.trim();
    if (id.isNotEmpty && nama.isNotEmpty) _namaOrang[id] = nama;
  }

  void _kosongkan() {
    _api.simpanToken(null);
    _pengguna = null;
    _province = allProvinces;
    _statistik = const StatistikPenyedia();
    _terakhirMuat = null;
    _penyegaran = null;
    _namaOrang.clear();
    _ulasanDimuat.clear();
    users.clear();
    orders.clear();
    reviews.clear();
    aktivitasKeamanan.clear();
    _favorites.clear();
    _recentIds.clear();
    daftarTalent.clear();
  }

  /// Loads all data. Returns false when the result was outdated and not used.
  Future<bool> muat({int? versi}) async {
    final saya = _pengguna;
    if (saya == null) return false;
    final nomor = ++_muatDimulai;
    final jasa = <Talent>[];
    final pesanan = <Pesanan>[];
    final log = <String>[];
    final dikenal = <Object?>[];
    List<Map<String, dynamic>> akun = const [];
    final favorit = <String>{};
    final recent = <String>[];
    var statistik = const StatistikPenyedia();

    if (saya.role == 'admin') {
      final hasil = await Future.wait([
        _api.daftar('/admin/users'),
        _api.daftar('/admin/services'),
        _api.daftar('/admin/orders'),
        _api.daftar('/admin/logs'),
      ]);
      akun = hasil[0];
      for (final row in hasil[1]) {
        jasa.add(Talent.fromJson(row));
        dikenal.add(row['owner']);
      }
      for (final row in hasil[2]) {
        pesanan.add(Pesanan.fromJson(row));
        dikenal.addAll([row['buyer'], row['seller']]);
      }
      for (final row in hasil[3]) {
        log.add('${row['details']}');
      }
    } else {
      final dasar = await Future.wait<dynamic>([
        _api.daftar('/services'),
        _api.daftar('/users/me/favorites'),
        _api.daftar('/orders'),
        _api.get('/users/me/recent'),
        _api.get('/payments/config'),
        if (saya.role == 'penyedia') _api.daftar('/users/me/services'),
        if (saya.role == 'penyedia')
          _api.daftar('/orders', query: {'view': 'incoming'}),
        if (saya.role == 'penyedia') _api.get('/dashboard/provider'),
      ]);
      final ids = <String>{};
      for (final row in dasar[0] as List<Map<String, dynamic>>) {
        jasa.add(Talent.fromJson(row));
        ids.add('${row['id']}');
        dikenal.add(row['owner']);
      }
      for (final row in dasar[1] as List<Map<String, dynamic>>) {
        favorit.add('${row['id']}');
      }
      final dilihatOrder = <String>{};
      for (final row in dasar[2] as List<Map<String, dynamic>>) {
        if (dilihatOrder.add('${row['id']}')) {
          pesanan.add(Pesanan.fromJson(row));
        }
        dikenal.addAll([row['buyer'], row['seller']]);
      }
      for (final row in (dasar[3] as List? ?? const [])) {
        if (row is Map && row['id'] != null) {
          recent.add('${row['id']}');
        }
      }
      if (dasar[4] is Map) {
        final cfg = Map<String, dynamic>.from(dasar[4] as Map);
        midtransEnabled = (cfg['midtransEnabled'] as bool?) ?? false;
        demoPaymentEnabled = (cfg['demoEnabled'] as bool?) ?? true;
      }
      if (saya.role == 'penyedia') {
        for (final row in dasar[5] as List<Map<String, dynamic>>) {
          if (ids.add('${row['id']}')) jasa.add(Talent.fromJson(row));
        }
        for (final row in dasar[6] as List<Map<String, dynamic>>) {
          if (dilihatOrder.add('${row['id']}')) {
            pesanan.add(Pesanan.fromJson(row));
          }
          dikenal.addAll([row['buyer'], row['seller']]);
        }
        if (dasar[7] is! Map) {
          throw const ApiException('Data penjualan tidak tersedia.');
        }
        final dashboard = Map<String, dynamic>.from(dasar[7] as Map);
        statistik = _bacaStatistik(dashboard);
        for (final review in dashboard['latestReviews'] as List? ?? const []) {
          dikenal.add(review['user']);
        }
      }
    }

    // The user may have logged out or saved something while this was loading.
    if (_pengguna?.id != saya.id) return false;
    if (versi != null && versi != _api.mutasi) return false;
    if (nomor < _muatDipakai) return false;
    _muatDipakai = nomor;

    daftarTalent
      ..clear()
      ..addAll(jasa);
    // Open pages keep a reference to their order, so update it in place.
    final lama = {for (final o in orders) o.id: o};
    orders
      ..clear()
      ..addAll(pesanan.map((o) => (lama[o.id]?..updateFrom(o)) ?? o));
    aktivitasKeamanan
      ..clear()
      ..addAll(log);
    _favorites
      ..clear()
      ..addAll(favorit);
    _recentIds
      ..clear()
      ..addAll(recent);
    _statistik = statistik;
    users.clear();
    for (final row in akun) {
      _catatPengguna(Pengguna.fromJson(row));
    }
    for (final row in dikenal) {
      _catatDariJson(row);
    }
    _catatPengguna(_pengguna!);
    _terakhirMuat = DateTime.now();
    notifyListeners();
    return true;
  }

  StatistikPenyedia _bacaStatistik(Map<String, dynamic> data) {
    for (final key in ['purchaseCount', 'revenue', 'rating', 'reviewCount']) {
      if (data[key] is! num) {
        throw const ApiException('Ringkasan penjualan tidak lengkap.');
      }
    }
    final sebaran = List<int>.filled(5, 0);
    for (final row in (data['distribution'] as List? ?? const [])) {
      final bintang = (row['rating'] as num).toInt().clamp(1, 5);
      sebaran[bintang - 1] = (row['count'] as num).toInt();
    }
    final terbeli = <String, int>{};
    for (final row in (data['perService'] as List? ?? const [])) {
      terbeli['${row['serviceId']}'] = (row['purchases'] as num).toInt();
    }
    final ulasan = <Ulasan>[];
    for (final row in (data['latestReviews'] as List? ?? const [])) {
      final map = Map<String, dynamic>.from(row as Map);
      ulasan.add(Ulasan.fromJson(map));
    }
    final jasa = <StatistikJasa>[];
    for (final row in (data['services'] as List? ?? const [])) {
      final talent = Talent.fromJson(Map<String, dynamic>.from(row as Map));
      jasa.add(StatistikJasa(talent: talent, terbeli: terbeli[talent.id] ?? 0));
    }
    return StatistikPenyedia(
      totalDibeli: (data['purchaseCount'] as num?)?.toInt() ?? 0,
      pendapatan: (data['revenue'] as num?)?.toInt() ?? 0,
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      jumlahUlasan: (data['reviewCount'] as num?)?.toInt() ?? 0,
      perJasa: jasa,
      sebaranBintang: sebaran,
      ulasanTerbaru: ulasan,
    );
  }

  List<Ulasan> ulasanJasa(String id) =>
      reviews.where((r) => r.talentId == id).toList();

  /// False until the reviews of a service were loaded at least once.
  bool ulasanDimuat(String id) => _ulasanDimuat.contains(id);

  int _nomorUlasan(String talentId) =>
      _urutanUlasan.update(talentId, (n) => n + 1, ifAbsent: () => 1);

  Future<void> muatUlasan(String talentId) async {
    final nomor = _nomorUlasan(talentId);
    final rows = await _api.daftar(
      '/services/${Uri.encodeComponent(talentId)}/reviews',
    );
    if (_urutanUlasan[talentId] != nomor || _pengguna == null) return;
    _ulasanDimuat.add(talentId);
    reviews.removeWhere((r) => r.talentId == talentId);
    for (final row in rows) {
      reviews.add(Ulasan.fromJson(row));
      _catatDariJson(row['user']);
    }
    notifyListeners();
  }

  /// Loads the current price, packages, and reviews of one service.
  Future<void> muatDetail(String id) async {
    if (!_jasaMilikSaya(id)) {
      await Future.wait([segarkanJasa(id), muatUlasan(id)]);
      return;
    }
    // Reviews of a hidden service are not available, not even to its owner.
    await segarkanJasa(id);
    if (daftarTalent.any((t) => t.id == id && t.tampil)) await muatUlasan(id);
  }

  bool _jasaMilikSaya(String id) =>
      isPenyedia &&
      daftarTalent.any((t) => t.id == id && t.ownerId == _pengguna?.id);

  Future<void> segarkanJasa(String id) async {
    await _segarkanJasa(id);
    refresh();
  }

  Future<void> _segarkanJasa(String id) async {
    final alamat = _jasaMilikSaya(id) ? '/users/me/services' : '/services';
    final awal = _api.mutasi;
    Talent? terbaru;
    try {
      final row = await _api.get('$alamat/${Uri.encodeComponent(id)}');
      if (row is Map) terbaru = Talent.fromJson(Map<String, dynamic>.from(row));
    } on ApiException catch (e) {
      if (e.status != 404) rethrow;
    }
    // A write that finished meanwhile already has newer data.
    if (awal != _api.mutasi) return;
    final i = daftarTalent.indexWhere((t) => t.id == id);
    if (i < 0) return;
    // The server no longer offers a service that it cannot find.
    daftarTalent[i] = terbaru ?? daftarTalent[i].copyWith(tampil: false);
  }

  Future<void> _segarkanProfil() async {
    final id = _pengguna?.id;
    if (id == null) return;
    final awal = _api.mutasi;
    final row = await _api.get('/auth/me');
    // Ignore a late answer for another session or from before a write.
    if (row is! Map || _pengguna?.id != id || '${row['id']}' != id) return;
    if (awal != _api.mutasi) return;
    final warna = _warnaAvatar[id];
    final data = Pengguna.fromJson(Map<String, dynamic>.from(row));
    final baru = warna == null ? data : data.copyWith(warnaAvatar: warna);
    _pengguna = baru;
    _catatPengguna(baru);
  }

  Future<void> _segarkanStatistik() async {
    if (!isPenyedia) return;
    final row = await _api.get('/dashboard/provider');
    if (row is Map) {
      _statistik = _bacaStatistik(Map<String, dynamic>.from(row));
      for (final review in row['latestReviews'] as List? ?? const []) {
        if (review is Map) _catatDariJson(review['user']);
      }
    }
  }

  Future<void> bukaUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw const ApiException('Tautan tidak dapat dibuka.');
    }
  }
}

PaketJasa? paketDariNama(Talent talent, String nama) {
  for (final paket in talent.paketLayanan) {
    if (paket.nama == nama) return paket;
  }
  return null;
}

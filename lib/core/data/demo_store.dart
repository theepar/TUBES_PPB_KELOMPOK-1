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

  DemoStore._();

  final _api = ApiClient.instance;

  final users = <Pengguna>[];

  final orders = <Pesanan>[];

  final reviews = <Ulasan>[];

  final aktivitasKeamanan = <String>[];

  final _favorites = <String>{};

  final _recentIds = <String>[];

  final _warnaAvatar = <String, int>{};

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
      users.where((u) => u.id == id).firstOrNull?.nama ?? 'Pengguna';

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

  void _catatPengguna(Pengguna user, {bool ringkas = false}) {
    final warna = _warnaAvatar[user.id];
    final i = users.indexWhere((u) => u.id == user.id);
    if (i >= 0 && ringkas) {
      final lama = users[i];
      users[i] = lama.copyWith(
        nama: user.nama.isNotEmpty ? user.nama : lama.nama,
        lokasi: user.lokasi.isNotEmpty ? user.lokasi : lama.lokasi,
        warnaAvatar: warna ?? lama.warnaAvatar,
      );
      return;
    }
    final baru = warna == null ? user : user.copyWith(warnaAvatar: warna);
    if (i < 0) {
      users.add(baru);
    } else {
      users[i] = baru;
    }
  }

  void _catatDariJson(Object? json) {
    if (json is Map) {
      _catatPengguna(
        Pengguna.fromJson(Map<String, dynamic>.from(json)),
        ringkas: true,
      );
    }
  }

  void _kosongkan() {
    _api.simpanToken(null);
    _pengguna = null;
    _province = allProvinces;
    _statistik = const StatistikPenyedia();
    users.clear();
    orders.clear();
    reviews.clear();
    aktivitasKeamanan.clear();
    _favorites.clear();
    _recentIds.clear();
    daftarTalent.clear();
  }

  Future<void> muat() async {
    final saya = _pengguna;
    if (saya == null) return;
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

    daftarTalent
      ..clear()
      ..addAll(jasa);
    orders
      ..clear()
      ..addAll(pesanan);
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
    _catatPengguna(saya);
    notifyListeners();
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

  Future<void> muatUlasan(String talentId) async {
    final rows = await _api.daftar(
      '/services/${Uri.encodeComponent(talentId)}/reviews',
    );
    reviews.removeWhere((r) => r.talentId == talentId);
    for (final row in rows) {
      reviews.add(Ulasan.fromJson(row));
      _catatDariJson(row['user']);
    }
    notifyListeners();
  }

  Future<void> _segarkanJasa(String id) async {
    try {
      final row = await _api.get('/services/${Uri.encodeComponent(id)}');
      if (row is Map) {
        final i = daftarTalent.indexWhere((t) => t.id == id);
        final updated = Talent.fromJson(Map<String, dynamic>.from(row));
        if (i >= 0) {
          daftarTalent[i] = updated;
        }
      }
    } on ApiException catch (e) {
      if (e.status != 404) rethrow;
    }
  }

  Future<void> _segarkanProfil() async {
    if (_pengguna == null) return;
    final row = await _api.get('/auth/me');
    if (row is Map) {
      final warna = _warnaAvatar[_pengguna!.id];
      final baru = Pengguna.fromJson(Map<String, dynamic>.from(row));
      _pengguna = warna == null ? baru : baru.copyWith(warnaAvatar: warna);
      _catatPengguna(_pengguna!);
    }
  }

  Future<void> _segarkanStatistik() async {
    if (!isPenyedia) return;
    final row = await _api.get('/dashboard/provider');
    if (row is Map) {
      _statistik = _bacaStatistik(Map<String, dynamic>.from(row));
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

import '../location/province.dart';
import 'paket_jasa.dart';

class Talent {
  final String id;
  final String ownerId;
  final String nama;
  final String bidang;
  final String lokasi;
  final bool tampil;

  /// Hidden by an admin. [tampil] is also false when the provider is blocked.
  final bool disembunyikan;
  final List<PaketJasa> paketLayanan;
  final double rating;
  final int jumlahUlasan;
  final int jumlahOrder;
  final String deskripsi;
  final String? portfolioUrl;
  final String image;
  final String category;
  final int days;

  const Talent({
    required this.id,
    this.ownerId = 'seller',
    required this.nama,
    required this.bidang,
    this.lokasi = 'Bandung',
    this.tampil = true,
    this.disembunyikan = false,
    required this.paketLayanan,
    required this.rating,
    required this.jumlahUlasan,
    required this.jumlahOrder,
    required this.deskripsi,
    this.portfolioUrl,
    this.image = '',
    this.category = 'desain',
    this.days = 3,
  });

  factory Talent.fromJson(Map<String, dynamic> json) {
    final owner = json['owner'] is Map
        ? Map<String, dynamic>.from(json['owner'] as Map)
        : null;
    final rawNama = '${owner?['name'] ?? ''}'.trim();
    final rawPortfolio = (json['portfolioUrl'] as String?)?.trim();
    final rawCategory = '${json['category'] ?? ''}'.trim();
    return Talent(
      id: '${json['id'] ?? ''}',
      ownerId: '${json['ownerId'] ?? owner?['id'] ?? ''}',
      nama: rawNama.isEmpty ? 'Penyedia' : rawNama,
      bidang: '${json['title'] ?? ''}',
      lokasi:
          provinceOf('${json['location'] ?? owner?['location'] ?? ''}') ??
          '${json['location'] ?? owner?['location'] ?? ''}',
      tampil:
          (json['available'] as bool?) ?? !((json['hidden'] as bool?) ?? false),
      disembunyikan: (json['hidden'] as bool?) ?? false,
      paketLayanan: ((json['packages'] as List?) ?? const [])
          .map((p) => PaketJasa.fromJson(Map<String, dynamic>.from(p as Map)))
          .toList(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      jumlahUlasan: (json['reviewCount'] as num?)?.toInt() ?? 0,
      jumlahOrder: (json['purchaseCount'] as num?)?.toInt() ?? 0,
      deskripsi: '${json['description'] ?? ''}',
      portfolioUrl: (rawPortfolio == null || rawPortfolio.isEmpty)
          ? null
          : rawPortfolio,
      image: '${json['image'] ?? ''}',
      category: rawCategory.isEmpty ? 'desain' : rawCategory,
      days: (json['days'] as num?)?.toInt() ?? 3,
    );
  }

  int get hargaMulai {
    if (paketLayanan.isEmpty) return 0;
    var minimum = paketLayanan.first.harga;
    for (final paket in paketLayanan) {
      if (paket.harga < minimum) minimum = paket.harga;
    }
    return minimum;
  }

  int hargaPaket(String nama) {
    for (final paket in paketLayanan) {
      if (paket.nama == nama) return paket.harga;
    }
    throw StateError('Pilihan layanan tidak tersedia');
  }

  Talent copyWith({
    String? bidang,
    String? lokasi,
    bool? tampil,
    bool? disembunyikan,
    String? nama,
    double? rating,
    int? jumlahUlasan,
    int? jumlahOrder,
    List<PaketJasa>? paketLayanan,
    String? deskripsi,
    String? portfolioUrl,
    bool hapusPortfolio = false,
    String? image,
    String? category,
    int? days,
  }) {
    return Talent(
      id: id,
      image: image ?? this.image,
      category: category ?? this.category,
      days: days ?? this.days,
      ownerId: ownerId,
      nama: nama ?? this.nama,
      bidang: bidang ?? this.bidang,
      lokasi: lokasi ?? this.lokasi,
      tampil: tampil ?? this.tampil,
      disembunyikan: disembunyikan ?? this.disembunyikan,
      paketLayanan: paketLayanan ?? this.paketLayanan,
      rating: rating ?? this.rating,
      jumlahUlasan: jumlahUlasan ?? this.jumlahUlasan,
      jumlahOrder: jumlahOrder ?? this.jumlahOrder,
      deskripsi: deskripsi ?? this.deskripsi,
      portfolioUrl: hapusPortfolio ? null : portfolioUrl ?? this.portfolioUrl,
    );
  }
}

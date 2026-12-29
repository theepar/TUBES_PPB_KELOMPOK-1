import '../network/api_client.dart';

class Pesanan {
  final String id;
  final String talentId;
  final String namaJasa;
  final String buyerId;
  final String sellerId;
  final String paket;
  final int harga;
  final String packageId;
  final String catatan;
  final DateTime tanggal;
  String status;
  String metode;
  String hasil;
  String keputusan;
  String alasan;
  DateTime? dibayarPada;
  bool disembunyikanBuyer;

  Pesanan({
    required this.id,
    required this.talentId,
    required this.namaJasa,
    required this.buyerId,
    required this.sellerId,
    required this.paket,
    required this.harga,
    this.packageId = '',
    this.catatan = '',
    this.status = 'menunggu_pembayaran',
    this.metode = 'bca',
    this.hasil = '',
    this.keputusan = '',
    this.alasan = '',
    this.dibayarPada,
    this.disembunyikanBuyer = false,
    DateTime? tanggal,
  }) : tanggal = tanggal ?? DateTime.now();

  factory Pesanan.fromJson(Map<String, dynamic> json) {
    final order = Pesanan(
      id: '${json['id'] ?? ''}',
      talentId: '${json['serviceId'] ?? ''}',
      namaJasa: '${json['serviceTitle'] ?? ''}',
      buyerId: '${json['buyerId'] ?? ''}',
      sellerId: '${json['sellerId'] ?? ''}',
      paket: '${json['packageName'] ?? ''}',
      packageId: '${json['packageId'] ?? ''}',
      harga: (json['price'] as num?)?.toInt() ?? 0,
      catatan: '${json['brief'] ?? ''}',
      status: '${json['status'] ?? 'menunggu_pembayaran'}',
      metode: '${json['paymentMethod'] ?? 'bca'}',
      hasil: '${json['resultUrl'] ?? ''}',
      keputusan: '${json['decision'] ?? ''}',
      alasan: '${json['complaint'] ?? ''}',
      tanggal:
          DateTime.tryParse('${json['createdAt'] ?? ''}') ??
          (throw const ApiException('Tanggal pesanan tidak valid.')),
      dibayarPada: DateTime.tryParse('${json['paidAt'] ?? ''}'),
    );
    order.disembunyikanBuyer = (json['hiddenForBuyer'] as bool?) ?? false;
    return order;
  }

  void updateFrom(Pesanan order) {
    status = order.status;
    metode = order.metode;
    hasil = order.hasil;
    keputusan = order.keputusan;
    alasan = order.alasan;
    dibayarPada = order.dibayarPada;
    disembunyikanBuyer = order.disembunyikanBuyer;
  }

  int get biayaLayanan => (harga * 0.05).round();
  int get total => harga + biayaLayanan;
  bool get sudahAkhir => ['selesai', 'direfund', 'dibatalkan'].contains(status);
}

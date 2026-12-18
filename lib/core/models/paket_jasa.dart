class PaketJasa {
  final String id;
  final String nama;
  final int harga;
  final String description;

  const PaketJasa({
    this.id = '',
    required this.nama,
    required this.harga,
    this.description = '',
  });

  factory PaketJasa.fromJson(Map<String, dynamic> json) => PaketJasa(
    id: '${json['id'] ?? ''}',
    nama: '${json['name'] ?? ''}',
    harga: (json['price'] as num?)?.toInt() ?? 0,
    description: '${json['description'] ?? ''}',
  );
}

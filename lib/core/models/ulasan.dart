class Ulasan {
  final String id;
  final String talentId;
  final String userId;
  final int rating;
  final String komentar;

  const Ulasan({
    required this.id,
    required this.talentId,
    required this.userId,
    required this.rating,
    required this.komentar,
  });

  factory Ulasan.fromJson(Map<String, dynamic> json) => Ulasan(
    id: '${json['id'] ?? ''}',
    talentId: '${json['serviceId'] ?? ''}',
    userId: '${json['userId'] ?? ''}',
    rating: (json['rating'] as num?)?.toInt() ?? 5,
    komentar: '${json['comment'] ?? ''}',
  );
}

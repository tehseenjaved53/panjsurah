class SurahModel {
  final int id;
  final String arabicName;
  final String englishName;
  final int displayOrder;
  final String status;
  final String? createdAt;

  SurahModel({
    required this.id,
    required this.arabicName,
    required this.englishName,
    required this.displayOrder,
    this.status = 'active',
    this.createdAt,
  });

  factory SurahModel.fromJson(Map<String, dynamic> json) {
    return SurahModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      arabicName: json['arabic_name']?.toString() ?? '',
      englishName: json['english_name']?.toString() ?? '',
      displayOrder: json['order'] is int
          ? json['order']
          : int.tryParse(json['order']?.toString() ?? '0') ?? 0,
      status: json['status']?.toString() ?? 'active',
      createdAt: json['created_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'arabic_name': arabicName,
      'english_name': englishName,
      'order': displayOrder,
      'status': status,
      'created_at': createdAt,
    };
  }
}

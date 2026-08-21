class SurahDetailModel {
  final int id;
  final int surahId;
  final String surahDetail;
  final String translationEn;
  final String translationUr;
  final String advantagesEn;
  final String advantagesUr;
  final String? created;

  SurahDetailModel({
    required this.id,
    required this.surahId,
    required this.surahDetail,
    required this.translationEn,
    required this.translationUr,
    required this.advantagesEn,
    required this.advantagesUr,
    this.created,
  });

  factory SurahDetailModel.fromJson(Map<String, dynamic> json) {
    return SurahDetailModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      surahId: json['surah_id'] is int
          ? json['surah_id']
          : int.tryParse(json['surah_id']?.toString() ?? '0') ?? 0,
      surahDetail: json['surah_detail']?.toString() ?? '',
      translationEn: json['translation_en']?.toString() ?? '',
      translationUr: json['translation_ur']?.toString() ?? '',
      advantagesEn: json['advantages_en']?.toString() ?? '',
      advantagesUr: json['advantages_ur']?.toString() ?? '',
      created: (json['created'] ?? json['created_at'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'surah_id': surahId,
      'surah_detail': surahDetail,
      'translation_en': translationEn,
      'translation_ur': translationUr,
      'advantages_en': advantagesEn,
      'advantages_ur': advantagesUr,
      'created': created,
    };
  }
}

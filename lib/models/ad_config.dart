class AdConfigModel {
  final int id;
  final String status;
  final String adUnitId;
  final String? placement;

  AdConfigModel({
    required this.id,
    required this.status,
    required this.adUnitId,
    this.placement,
  });

  factory AdConfigModel.fromJson(Map<String, dynamic> json) {
    return AdConfigModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      status: json['status']?.toString() ?? 'active',
      adUnitId: json['ad_unit_id']?.toString() ?? json['adUnitId']?.toString() ?? 'ca-app-pub-3940256099942544/6300978111',
      placement: json['placement']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'ad_unit_id': adUnitId,
      'placement': placement,
    };
  }
}

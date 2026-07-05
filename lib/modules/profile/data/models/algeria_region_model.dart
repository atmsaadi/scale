class AlgeriaRegionModel {
  final int id;
  final String wilayaCode;
  final String wilayaName;
  final String dairaName;
  final String communeName;

  const AlgeriaRegionModel({
    required this.id,
    required this.wilayaCode,
    required this.wilayaName,
    required this.dairaName,
    required this.communeName,
  });

  factory AlgeriaRegionModel.fromJson(Map<String, dynamic> json) {
    return AlgeriaRegionModel(
      id: json['id'],
      wilayaCode: json['wilaya_code'],
      wilayaName: json['wilaya_name'],
      dairaName: json['daira_name'],
      communeName: json['commune_name'],
    );
  }
}

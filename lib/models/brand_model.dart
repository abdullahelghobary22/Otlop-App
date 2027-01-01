class BrandModel {
  const BrandModel({required this.id, required this.name});

  final int id;
  final String name;

  String get initial => name.isEmpty ? '?' : name[0].toUpperCase();

  factory BrandModel.fromJson(dynamic json) {
    if (json is! Map) {
      throw const FormatException('Invalid brand data');
    }
    return BrandModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
    );
  }

  static List<BrandModel> listFromJson(dynamic payload) {
    if (payload is! List) {
      throw const FormatException('Unexpected brands response format');
    }
    return payload.map(BrandModel.fromJson).toList(growable: false);
  }
}

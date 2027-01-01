class HomeCategoryModel {
  const HomeCategoryModel({
    required this.name,
    this.id = 0,
    this.pictureUrl = '',
  });

  final int id;
  final String name;
  final String pictureUrl;

  factory HomeCategoryModel.fromJson(dynamic json) {
    if (json is! Map) {
      throw const FormatException('Invalid category data');
    }
    return HomeCategoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      pictureUrl: json['pictureUrl'] as String? ?? '',
    );
  }

  static List<HomeCategoryModel> listFromJson(dynamic payload) {
    if (payload is! List) {
      throw const FormatException('Unexpected categories response format');
    }
    return payload.map(HomeCategoryModel.fromJson).toList(growable: false);
  }

  static List<HomeCategoryModel> fromProductPayload(dynamic payload) {
    if (payload is! Map || payload['data'] is! List) {
      throw const FormatException('Unexpected products response format');
    }

    final categories = <String, HomeCategoryModel>{};
    for (final product in payload['data'] as List) {
      if (product is! Map || product['category'] is! String) {
        throw const FormatException('Product is missing a category');
      }
      final name = (product['category'] as String).trim();
      if (name.isEmpty) {
        throw const FormatException('Product category cannot be empty');
      }
      categories[name] = HomeCategoryModel(
        id: (product['categoryId'] as num?)?.toInt() ?? 0,
        name: name,
      );
    }
    return categories.values.toList(growable: false);
  }
}

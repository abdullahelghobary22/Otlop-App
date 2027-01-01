class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.pictureUrl,
    required this.price,
    required this.brandId,
    required this.brand,
    required this.categoryId,
    required this.category,
  });

  final int id;
  final String name;
  final String description;
  final String pictureUrl;
  final double price;
  final int brandId;
  final String brand;
  final int categoryId;
  final String category;

  String get priceLabel {
    return price == price.roundToDouble()
        ? price.toStringAsFixed(0)
        : price.toStringAsFixed(2);
  }

  factory ProductModel.fromJson(dynamic json) {
    if (json is! Map) {
      throw const FormatException('Invalid product data');
    }
    return ProductModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      pictureUrl: json['pictureUrl'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      brandId: (json['brandId'] as num?)?.toInt() ?? 0,
      brand: json['brand'] as String? ?? '',
      categoryId: (json['categoryId'] as num?)?.toInt() ?? 0,
      category: json['category'] as String? ?? '',
    );
  }

  static List<ProductModel> listFromPayload(dynamic payload) {
    if (payload is! Map || payload['data'] is! List) {
      throw const FormatException('Unexpected products response format');
    }
    return (payload['data'] as List)
        .map(ProductModel.fromJson)
        .toList(growable: false);
  }

  static int countFromPayload(dynamic payload) {
    if (payload is Map && payload['count'] is num) {
      return (payload['count'] as num).toInt();
    }
    return listFromPayload(payload).length;
  }
}

class BasketItemModel {
  const BasketItemModel({
    required this.id,
    required this.productName,
    required this.price,
    required this.pictureUrl,
    required this.category,
    required this.brand,
    required this.quantity,
  });

  final int id;
  final String productName;
  final double price;
  final String pictureUrl;
  final String category;
  final String brand;
  final int quantity;

  double get lineTotal => price * quantity;

  String get priceLabel => _money(price);
  String get lineTotalLabel => _money(lineTotal);

  BasketItemModel copyWith({int? quantity}) {
    return BasketItemModel(
      id: id,
      productName: productName,
      price: price,
      pictureUrl: pictureUrl,
      category: category,
      brand: brand,
      quantity: quantity ?? this.quantity,
    );
  }

  factory BasketItemModel.fromJson(dynamic json) {
    final map = json is Map ? json : const {};
    return BasketItemModel(
      id: (map['id'] as num?)?.toInt() ?? 0,
      productName: map['productName'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      pictureUrl: map['pictureUrl'] as String? ?? '',
      category: map['category'] as String? ?? '',
      brand: map['brand'] as String? ?? '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
    );
  }
}

class BasketModel {
  const BasketModel({required this.id, required this.items});

  final String id;
  final List<BasketItemModel> items;

  static const empty = BasketModel(id: '', items: []);

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal => items.fold(0, (sum, item) => sum + item.lineTotal);
  String get subtotalLabel => _money(subtotal);
  bool get isEmpty => items.isEmpty;

  factory BasketModel.fromJson(dynamic json) {
    if (json is! Map) return empty;
    final rawItems = json['items'];
    return BasketModel(
      id: json['id'] as String? ?? '',
      items: rawItems is List
          ? rawItems.map(BasketItemModel.fromJson).toList(growable: false)
          : const [],
    );
  }
}

String _money(double value) {
  return value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);
}

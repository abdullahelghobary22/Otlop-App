import 'package:otlop_app/models/address_model.dart';

class OrderItemModel {
  const OrderItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.pictureUrl,
    required this.quantity,
    required this.price,
  });

  final int id;
  final int productId;
  final String productName;
  final String pictureUrl;
  final int quantity;
  final double price;

  double get lineTotal => price * quantity;
  String get priceLabel => _money(price);
  String get lineTotalLabel => _money(lineTotal);

  factory OrderItemModel.fromJson(dynamic json) {
    final map = json is Map ? json : const {};
    return OrderItemModel(
      id: (map['id'] as num?)?.toInt() ?? 0,
      productId: (map['productId'] as num?)?.toInt() ?? 0,
      productName: map['productName'] as String? ?? '',
      pictureUrl: map['pictureUrl'] as String? ?? '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      price: (map['price'] as num?)?.toDouble() ?? 0,
    );
  }
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.buyerEmail,
    required this.shippingAddress,
    required this.status,
    required this.orderDate,
    required this.items,
    required this.deliveryMethod,
    required this.deliveryCost,
    required this.subTotal,
    required this.total,
  });

  final int id;
  final String buyerEmail;
  final AddressModel? shippingAddress;
  final String status;
  final DateTime? orderDate;
  final List<OrderItemModel> items;
  final String deliveryMethod;
  final double deliveryCost;
  final double subTotal;
  final double total;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);
  String get totalLabel => _money(total);
  String get subTotalLabel => _money(subTotal);
  String get deliveryCostLabel => _money(deliveryCost);

  String get dateLabel {
    final date = orderDate;
    if (date == null) return '';
    final local = date.toLocal();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[local.month - 1]} ${local.day}, ${local.year}';
  }

  factory OrderModel.fromJson(dynamic json) {
    final map = json is Map ? json : const {};
    final rawItems = map['items'];
    return OrderModel(
      id: (map['id'] as num?)?.toInt() ?? 0,
      buyerEmail: map['buyerEmail'] as String? ?? '',
      shippingAddress: map['shippingAddress'] is Map
          ? AddressModel.fromJson(map['shippingAddress'])
          : null,
      status: map['status'] as String? ?? '',
      orderDate: DateTime.tryParse(map['orderDate'] as String? ?? ''),
      items: rawItems is List
          ? rawItems.map(OrderItemModel.fromJson).toList(growable: false)
          : const [],
      deliveryMethod: map['deliveryMethod'] as String? ?? '',
      deliveryCost: (map['deliveryCost'] as num?)?.toDouble() ?? 0,
      subTotal: (map['subTotal'] as num?)?.toDouble() ?? 0,
      total: (map['total'] as num?)?.toDouble() ?? 0,
    );
  }

  static List<OrderModel> listFromJson(dynamic json) {
    if (json is! List) return const [];
    return json.map(OrderModel.fromJson).toList(growable: false);
  }
}

class DeliveryMethodModel {
  const DeliveryMethodModel({
    required this.id,
    required this.shortName,
    required this.description,
    required this.cost,
    required this.deliveryTime,
  });

  final int id;
  final String shortName;
  final String description;
  final double cost;
  final String deliveryTime;

  String get costLabel => _money(cost);

  factory DeliveryMethodModel.fromJson(dynamic json) {
    final map = json is Map ? json : const {};
    return DeliveryMethodModel(
      id: (map['id'] as num?)?.toInt() ?? 0,
      shortName: map['shortName'] as String? ?? '',
      description: map['description'] as String? ?? '',
      cost: (map['cost'] as num?)?.toDouble() ?? 0,
      deliveryTime: map['deliveryTime'] as String? ?? '',
    );
  }

  static List<DeliveryMethodModel> listFromJson(dynamic json) {
    if (json is! List) return const [];
    return json.map(DeliveryMethodModel.fromJson).toList(growable: false);
  }
}

String _money(double value) {
  return value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);
}

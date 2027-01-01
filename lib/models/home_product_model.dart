class HomeProductModel {
  const HomeProductModel({
    required this.name,
    required this.brand,
    required this.category,
    required this.price,
    required this.imageAsset,
  });

  final String name;
  final String brand;
  final String category;
  final int price;
  final String imageAsset;

  static const List<HomeProductModel> popularProducts = [
    HomeProductModel(
      name: 'Double Caramel Frappuccino',
      brand: 'Starbucks',
      category: 'Frappuccino',
      price: 200,
      imageAsset: 'assets/images/mosha.png',
    ),
    HomeProductModel(
      name: 'Vanilla Latte',
      brand: 'Costa',
      category: 'Latte',
      price: 155,
      imageAsset: 'assets/images/vanilla_late.png',
    ),
    HomeProductModel(
      name: 'Glazed Donuts',
      brand: 'Cilantro',
      category: 'Bakery',
      price: 120,
      imageAsset: 'assets/images/Product image.png',
    ),
    HomeProductModel(
      name: 'Classic Mocha',
      brand: 'Starbucks',
      category: 'Mocha',
      price: 175,
      imageAsset: 'assets/images/Image.png',
    ),
  ];
}

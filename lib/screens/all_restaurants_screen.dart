import 'package:flutter/material.dart';
import 'package:otlop_app/constants/home_constants.dart';
import 'package:otlop_app/models/brand_model.dart';
import 'package:otlop_app/screens/restaurant_details_screen.dart';
import 'package:otlop_app/services/products_service.dart';
import 'package:otlop_app/widgets/buttom_navigationbar.dart';

class _RestaurantSummary {
  const _RestaurantSummary({
    required this.brand,
    required this.itemCount,
    required this.categories,
    required this.imageUrl,
  });

  final BrandModel brand;
  final int itemCount;
  final List<String> categories;
  final String imageUrl;
}

class AllRestaurantsScreen extends StatefulWidget {
  const AllRestaurantsScreen({this.brandsLoader, super.key});

  final Future<List<BrandModel>> Function()? brandsLoader;

  @override
  State<AllRestaurantsScreen> createState() => _AllRestaurantsScreenState();
}

class _AllRestaurantsScreenState extends State<AllRestaurantsScreen> {
  late Future<List<_RestaurantSummary>> _future;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<_RestaurantSummary>> _load() async {
    const service = ProductsService();
    final brands = await (widget.brandsLoader?.call() ?? service.getBrands());
    if (widget.brandsLoader != null) {
      return brands
          .map(
            (brand) => _RestaurantSummary(
              brand: brand,
              itemCount: 0,
              categories: const [],
              imageUrl: '',
            ),
          )
          .toList();
    }
    return Future.wait(
      brands.map((brand) async {
        final page = await service.getProducts(brandId: brand.id);
        return _RestaurantSummary(
          brand: brand,
          itemCount: page.count,
          categories: page.products
              .map((product) => product.category)
              .toSet()
              .take(3)
              .toList(),
          imageUrl: page.products.isEmpty
              ? ''
              : page.products.first.pictureUrl,
        );
      }),
    );
  }

  void _retry() {
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeConstants.background,
      bottomNavigationBar: const MainBottomNavigationBar(currentIndex: 1),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new_outlined),
                  ),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Explore',
                          style: TextStyle(
                            color: HomeConstants.muted,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          'Restaurants',
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            color: HomeConstants.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
              child: TextField(
                onChanged: (value) => setState(() => _search = value),
                decoration: InputDecoration(
                  hintText: 'Search restaurants or dishes',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: HomeConstants.border,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: HomeConstants.border,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<_RestaurantSummary>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: HomeConstants.accent,
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Could not load restaurants.'),
                          TextButton(
                            onPressed: _retry,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }
                  final query = _search.trim().toLowerCase();
                  final restaurants = snapshot.data!.where((item) {
                    return query.isEmpty ||
                        item.brand.name.toLowerCase().contains(query) ||
                        item.categories.any(
                          (category) =>
                              category.toLowerCase().contains(query),
                        );
                  }).toList();

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                    children: [
                      Text(
                        '${restaurants.length} RESTAURANTS',
                        style: const TextStyle(
                          color: HomeConstants.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (restaurants.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: Text('No restaurants found.')),
                        ),
                      for (final item in restaurants) ...[
                        _card(item),
                        const SizedBox(height: 16),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(_RestaurantSummary item) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => RestaurantDetailsScreen(brand: item.brand),
          ),
        );
      },
      borderRadius: BorderRadius.circular(22),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: HomeConstants.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.imageUrl.isEmpty)
              Image.asset(
                'assets/images/Brand header.png',
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
              )
            else
              Image.network(
                item.imageUrl,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Image.asset(
                  'assets/images/Brand header.png',
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFECE7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      item.brand.initial,
                      style: const TextStyle(
                        color: HomeConstants.accent,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.brand.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: HomeConstants.text,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.categories.isEmpty
                              ? 'Coffee & desserts'
                              : item.categories.join(' • '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: HomeConstants.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (item.itemCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        '${item.itemCount} items',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

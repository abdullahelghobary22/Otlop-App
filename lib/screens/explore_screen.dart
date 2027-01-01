import 'package:flutter/material.dart';
import 'package:otlop_app/constants/home_constants.dart';
import 'package:otlop_app/models/brand_model.dart';
import 'package:otlop_app/models/home_category_model.dart';
import 'package:otlop_app/screens/all_restaurants_screen.dart';
import 'package:otlop_app/screens/product_list_screen.dart';
import 'package:otlop_app/screens/restaurant_details_screen.dart';
import 'package:otlop_app/services/products_service.dart';
import 'package:otlop_app/widgets/buttom_navigationbar.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    this.categoriesLoader,
    this.brandsLoader,
    super.key,
  });

  final Future<List<HomeCategoryModel>> Function()? categoriesLoader;
  final Future<List<BrandModel>> Function()? brandsLoader;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late Future<(List<HomeCategoryModel>, List<BrandModel>)> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<(List<HomeCategoryModel>, List<BrandModel>)> _load() async {
    const service = ProductsService();
    final categories = await (widget.categoriesLoader?.call() ??
        service.getCategories());
    final brands = await (widget.brandsLoader?.call() ?? service.getBrands());
    return (categories, brands);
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
        child: FutureBuilder<(List<HomeCategoryModel>, List<BrandModel>)>(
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
                    const Text('Could not load Explore.'),
                    TextButton(onPressed: _retry, child: const Text('Retry')),
                  ],
                ),
              );
            }
            final (categories, brands) = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
              children: [
                const Text(
                  'Explore',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: HomeConstants.text,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Browse by category or brand',
                  style: TextStyle(color: HomeConstants.muted),
                ),
                const SizedBox(height: 24),
                const Text(
                  'CATEGORIES',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                    color: HomeConstants.muted,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: categories.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 92,
                  ),
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    return InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ProductListScreen(
                              title: category.name,
                              categoryId: category.id,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: HomeConstants.border),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: category.pictureUrl.isEmpty
                                  ? Container(
                                      width: 52,
                                      height: 52,
                                      color: const Color(0xFFFFECE7),
                                      child: const Icon(
                                        Icons.local_cafe_outlined,
                                        color: HomeConstants.accent,
                                      ),
                                    )
                                  : Image.network(
                                      category.pictureUrl,
                                      width: 52,
                                      height: 52,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Container(
                                        width: 52,
                                        height: 52,
                                        color: const Color(0xFFFFECE7),
                                        child: const Icon(
                                          Icons.local_cafe_outlined,
                                          color: HomeConstants.accent,
                                        ),
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                category.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: HomeConstants.text,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 26),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'BRANDS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.2,
                          color: HomeConstants.muted,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AllRestaurantsScreen(),
                          ),
                        );
                      },
                      child: const Text('See all restaurants'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final brand in brands) ...[
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              RestaurantDetailsScreen(brand: brand),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: HomeConstants.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFECE7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              brand.initial,
                              style: const TextStyle(
                                color: HomeConstants.accent,
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              brand.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: HomeConstants.text,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: HomeConstants.muted,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

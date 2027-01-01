import 'package:flutter/material.dart';
import 'package:otlop_app/constants/home_constants.dart';
import 'package:otlop_app/models/brand_model.dart';
import 'package:otlop_app/models/home_category_model.dart';
import 'package:otlop_app/models/product_model.dart';
import 'package:otlop_app/screens/all_restaurants_screen.dart';
import 'package:otlop_app/screens/details_screen.dart';
import 'package:otlop_app/screens/explore_screen.dart';
import 'package:otlop_app/screens/product_list_screen.dart';
import 'package:otlop_app/screens/restaurant_details_screen.dart';
import 'package:otlop_app/services/api_client.dart';
import 'package:otlop_app/services/basket_service.dart';
import 'package:otlop_app/services/products_service.dart';
import 'package:otlop_app/widgets/buttom_navigationbar.dart';
import 'package:otlop_app/widgets/home_product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    this.categoryLoader,
    this.brandsLoader,
    this.productsLoader,
    super.key,
  });

  final Future<List<HomeCategoryModel>> Function()? categoryLoader;
  final Future<List<BrandModel>> Function()? brandsLoader;
  final Future<List<ProductModel>> Function()? productsLoader;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _cartCount = 0;
  Future<List<HomeCategoryModel>>? _categoriesRequest;
  Future<List<BrandModel>>? _brandsRequest;
  Future<List<ProductModel>>? _productsRequest;
  final _searchController = TextEditingController();

  bool get _hasInjectedLoaders =>
      widget.categoryLoader != null ||
      widget.brandsLoader != null ||
      widget.productsLoader != null;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
 final pageWidth =
    MediaQuery.of(context).size.width -
    HomeConstants.horizontalPadding * 2;

final cardWidth = (pageWidth - 8) / 2;

final cardHeight = cardWidth * 0.82 + 125;

    return Scaffold(
      backgroundColor: HomeConstants.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  HomeConstants.horizontalPadding,
                  8,
                  HomeConstants.horizontalPadding,
                  12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildGreeting(),
                    const SizedBox(height: 16),
                    const Text(
                      HomeConstants.headline,
                      style: TextStyle(
                        color: HomeConstants.text,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        height: 1.08,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildDeliveryAddress(),
                    const SizedBox(height: 12),
                    _buildSearchRow(),
                    const SizedBox(height: 16),
                    _buildOfferBanner(),
                    const SizedBox(height: HomeConstants.sectionSpacing),
                    _buildSectionTitle(
                      HomeConstants.categoriesTitle,
                      onSeeAll: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ExploreScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    _buildCategories(),
                    const SizedBox(height: HomeConstants.sectionSpacing),
                    _buildSectionTitle(
                      HomeConstants.brandsTitle,
                      onSeeAll: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const AllRestaurantsScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    _buildBrands(),
                    const SizedBox(height: HomeConstants.sectionSpacing),
                    const Text(
                      HomeConstants.popularTitle,
                      style: TextStyle(
                        color: HomeConstants.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildPopularProducts(cardHeight),
                  ],
                ),
              ),
            ),
            MainBottomNavigationBar(currentIndex: 0, cartCount: _cartCount),
          ],
        ),
      ),
    );
  }

  Widget _buildGreeting() {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFFFFECE7),
            shape: BoxShape.circle,
          ),
          child: const Text(
            'A',
            style: TextStyle(
              color: HomeConstants.accent,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                HomeConstants.greeting,
                style: TextStyle(color: HomeConstants.muted, fontSize: 12),
              ),
              Text(
                (ApiClient.displayName == null ||
                        ApiClient.displayName!.isEmpty)
                    ? HomeConstants.customerName
                    : ApiClient.displayName!.split(' ').first,
                style: TextStyle(
                  color: HomeConstants.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: HomeConstants.border),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.notifications_none,
                size: 27,
                color: HomeConstants.text,
              ),
              Positioned(
                right: 8,
                top: 7,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: HomeConstants.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryAddress() {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: HomeConstants.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.location_on_outlined,
            color: HomeConstants.accent,
            size: 22,
          ),
          const SizedBox(width: 6),
          const Text(
            '${HomeConstants.deliverTo} ',
            style: TextStyle(color: HomeConstants.muted, fontSize: 12),
          ),
          const Expanded(
            child: Text(
              HomeConstants.deliveryAddress,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: HomeConstants.text,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Icon(Icons.keyboard_arrow_down, size: 20),
        ],
      ),
    );
  }

  Widget _buildSearchRow() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48,
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {
                if (value.trim().isEmpty) return;
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProductListScreen(
                      title: 'Search',
                      initialSearch: value.trim(),
                    ),
                  ),
                );
              },
              style: const TextStyle(color: HomeConstants.text, fontSize: 14),
              decoration: InputDecoration(
                hintText: HomeConstants.searchHint,
                hintStyle: const TextStyle(
                  color: HomeConstants.muted,
                  fontSize: 14,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  size: 22,
                  color: HomeConstants.muted,
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 44,
                  minHeight: 44,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                  borderSide: const BorderSide(color: HomeConstants.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                  borderSide: const BorderSide(color: HomeConstants.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(9),
                  borderSide: const BorderSide(color: HomeConstants.accent),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 46,
          height: 48,
          child: IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ExploreScreen(),
                ),
              );
            },
            padding: EdgeInsets.zero,
            style: IconButton.styleFrom(
              backgroundColor: HomeConstants.accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.tune, size: 23),
            tooltip: 'Filters',
          ),
        ),
      ],
    );
  }

  Widget _buildOfferBanner() {
    return Container(
      height: 140,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF5737), Color(0xFFFF9270)],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -38,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    HomeConstants.offerTag,
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 3),
                const SizedBox(
                  width: 220,
                  child: Text(
                    HomeConstants.offerTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        '${HomeConstants.offerCodePrefix} ',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.24),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          HomeConstants.offerCode,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 3),
                      const Text(
                        HomeConstants.offerCodeSuffix,
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            right: 18,
            bottom: 18,
            child: Icon(
              Icons.local_offer_outlined,
              color: Colors.white70,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, {VoidCallback? onSeeAll}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: HomeConstants.text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        InkWell(
          onTap: onSeeAll,
          child: const Text(
            HomeConstants.seeAll,
            style: TextStyle(
              color: HomeConstants.accent,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategories() {
    final categoriesFuture = _categoriesRequest ??= _loadCategories();

    return FutureBuilder<List<HomeCategoryModel>>(
      future: categoriesFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Could not load categories: ${snapshot.error}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: HomeConstants.muted, fontSize: 14),
              ),
              TextButton(
                onPressed: _retryCategories,
                style: TextButton.styleFrom(
                  foregroundColor: HomeConstants.accent,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Retry', style: TextStyle(fontSize: 14)),
              ),
            ],
          );
        }

        if (!snapshot.hasData) {
          return const SizedBox(
            height: 55,
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: HomeConstants.accent,
                ),
              ),
            ),
          );
        }

        final categories = snapshot.data!;
        if (categories.isEmpty) {
          return const SizedBox(
            height: 44,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'No categories available',
                style: TextStyle(color: HomeConstants.muted, fontSize: 14),
              ),
            ),
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var index = 0; index < categories.length; index++) ...[
                SizedBox(
                  width: 76,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ProductListScreen(
                            title: categories[index].name,
                            categoryId: categories[index].id,
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: HomeConstants.border),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: categories[index].pictureUrl.isEmpty
                            ? Icon(
                                _categoryIcon(categories[index].name),
                                color: HomeConstants.muted,
                                size: 26,
                              )
                            : Image.network(
                                categories[index].pictureUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Icon(
                                  _categoryIcon(categories[index].name),
                                  color: HomeConstants.muted,
                                  size: 26,
                                ),
                              ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        categories[index].name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: HomeConstants.text,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    ),
                  ),
                ),
                if (index != categories.length - 1) const SizedBox(width: 6),
              ],
            ],
          ),
        );
      },
    );
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'cake':
      case 'donuts':
        return Icons.cake_outlined;
      case 'salad':
        return Icons.eco_outlined;
      case 'frappuccino':
      case 'latte':
      case 'macchiato':
      case 'matcha':
      case 'mocha':
        return Icons.local_cafe_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  Future<List<HomeCategoryModel>> _loadCategories() {
    return widget.categoryLoader?.call() ?? const ProductsService().getCategories();
  }

  void _retryCategories() {
    setState(() {
      _categoriesRequest = _loadCategories();
    });
  }

  Widget _buildBrands() {
    final brandsFuture = _brandsRequest ??= _loadBrands();
    return FutureBuilder<List<BrandModel>>(
      future: brandsFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return TextButton(
            onPressed: () {
              setState(() {
                _brandsRequest = _loadBrands();
              });
            },
            child: const Text('Could not load brands. Retry'),
          );
        }
        if (!snapshot.hasData) {
          return const SizedBox(
            height: 46,
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: HomeConstants.accent,
                ),
              ),
            ),
          );
        }
        final brands = snapshot.data!;
        if (brands.isEmpty) {
          return const Text(
            'No brands available',
            style: TextStyle(color: HomeConstants.muted, fontSize: 14),
          );
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var index = 0; index < brands.length; index++) ...[
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            RestaurantDetailsScreen(brand: brands[index]),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(9),
                  child: Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: HomeConstants.border),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFECE7),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            brands[index].initial,
                            style: const TextStyle(
                              color: HomeConstants.accent,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          brands[index].name,
                          style: const TextStyle(
                            color: HomeConstants.text,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (index != brands.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<List<BrandModel>> _loadBrands() {
    if (widget.brandsLoader != null) return widget.brandsLoader!();
    if (_hasInjectedLoaders) return Future.value(const []);
    return const ProductsService().getBrands();
  }

  Widget _buildPopularProducts(double cardHeight) {
    final productsFuture = _productsRequest ??= _loadProducts();
    return FutureBuilder<List<ProductModel>>(
      future: productsFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return TextButton(
            onPressed: () {
              setState(() {
                _productsRequest = _loadProducts();
              });
            },
            child: const Text('Could not load products. Retry'),
          );
        }
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: CircularProgressIndicator(color: HomeConstants.accent),
            ),
          );
        }
        final products = snapshot.data!.take(6).toList();
        if (products.isEmpty) {
          return const Text(
            'No products available',
            style: TextStyle(color: HomeConstants.muted),
          );
        }
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            mainAxisExtent: cardHeight,
          ),
          itemBuilder: (context, index) {
            final product = products[index];
            return HomeProductCard(
              product: product,
              onAdd: () => _addToCart(product),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DetailsScreen(product: product),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<List<ProductModel>> _loadProducts() async {
    if (widget.productsLoader != null) return widget.productsLoader!();
    if (_hasInjectedLoaders) return const [];
    final page = await const ProductsService().getProducts(pageSize: 20);
    return page.products;
  }

  Future<void> _addToCart(ProductModel product) async {
    try {
      await const BasketService().addItem(productId: product.id);
      if (!mounted) return;
      setState(() {
        _cartCount++;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${product.name} added to cart.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }
}

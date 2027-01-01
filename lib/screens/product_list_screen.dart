import 'package:flutter/material.dart';
import 'package:otlop_app/constants/home_constants.dart';
import 'package:otlop_app/models/product_model.dart';
import 'package:otlop_app/screens/details_screen.dart';
import 'package:otlop_app/services/basket_service.dart';
import 'package:otlop_app/services/products_service.dart';
import 'package:otlop_app/widgets/home_product_card.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({
    required this.title,
    this.categoryId,
    this.brandId,
    this.initialSearch = '',
    this.productsLoader,
    super.key,
  });

  final String title;
  final int? categoryId;
  final int? brandId;
  final String initialSearch;
  final Future<List<ProductModel>> Function(String search)? productsLoader;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late Future<List<ProductModel>> _future;
  late String _search;
  String _sort = 'Relevance';

  static const _sorts = ['Relevance', 'Price ↑', 'Price ↓', 'A – Z'];

  @override
  void initState() {
    super.initState();
    _search = widget.initialSearch;
    _future = _load();
  }

  Future<List<ProductModel>> _load() async {
    if (widget.productsLoader != null) {
      return widget.productsLoader!(_search);
    }
    final page = await const ProductsService().getProducts(
      categoryId: widget.categoryId,
      brandId: widget.brandId,
      search: _search,
    );
    return page.products;
  }

  void _submitSearch(String value) {
    setState(() {
      _search = value;
      _future = _load();
    });
  }

  Future<void> _add(ProductModel product) async {
    try {
      await const BasketService().addItem(productId: product.id);
      if (!mounted) return;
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

  List<ProductModel> _sorted(List<ProductModel> products) {
    final result = [...products];
    switch (_sort) {
      case 'Price ↑':
        result.sort((a, b) => a.price.compareTo(b.price));
      case 'Price ↓':
        result.sort((a, b) => b.price.compareTo(a.price));
      case 'A – Z':
        result.sort((a, b) => a.name.compareTo(b.name));
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeConstants.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 18, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new_outlined),
                  ),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: HomeConstants.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
              child: TextField(
                controller: TextEditingController(text: _search),
                onSubmitted: _submitSearch,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search products...',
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
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                children: [
                  for (final sort in _sorts) ...[
                    InkWell(
                      onTap: () => setState(() => _sort = sort),
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: _sort == sort
                              ? HomeConstants.accent
                              : Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: _sort == sort
                                ? HomeConstants.accent
                                : HomeConstants.border,
                          ),
                        ),
                        child: Text(
                          sort,
                          style: TextStyle(
                            color: _sort == sort
                                ? Colors.white
                                : HomeConstants.text,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<ProductModel>>(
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
                          const Text('Could not load products.'),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _future = _load();
                              });
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }
                  final products = _sorted(snapshot.data!);
                  if (products.isEmpty) {
                    return const Center(child: Text('No products found.'));
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                        child: Text(
                          '${products.length} items',
                          style: const TextStyle(
                            color: HomeConstants.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                          itemCount: products.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent: 230,
                              ),
                          itemBuilder: (context, index) {
                            final product = products[index];
                            return HomeProductCard(
                              product: product,
                              onAdd: () => _add(product),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        DetailsScreen(product: product),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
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
}

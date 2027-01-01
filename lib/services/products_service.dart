import 'package:otlop_app/models/brand_model.dart';
import 'package:otlop_app/models/home_category_model.dart';
import 'package:otlop_app/models/product_model.dart';
import 'package:otlop_app/services/api_client.dart';

class ProductsPage {
  const ProductsPage({required this.products, required this.count});

  final List<ProductModel> products;
  final int count;
}

class ProductsService {
  const ProductsService();

  Future<ProductsPage> getProducts({
    int? brandId,
    int? categoryId,
    String? search,
    int pageIndex = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await ApiClient.create().get<dynamic>(
        '/Products',
        queryParameters: {
          'PageIndex': pageIndex,
          'PageSize': pageSize,
          'brandId': ?brandId,
          'categoryId': ?categoryId,
          if (search != null && search.trim().isNotEmpty)
            'Search': search.trim(),
        },
      );
      return ProductsPage(
        products: ProductModel.listFromPayload(response.data),
        count: ProductModel.countFromPayload(response.data),
      );
    } catch (error) {
      throw ApiClient.mapError(error);
    }
  }

  Future<ProductModel> getProductById(int id) async {
    try {
      final response = await ApiClient.create().get<dynamic>('/Products/$id');
      return ProductModel.fromJson(response.data);
    } catch (error) {
      throw ApiClient.mapError(error);
    }
  }

  Future<List<BrandModel>> getBrands() async {
    try {
      final response = await ApiClient.create().get<dynamic>(
        '/Products/brands',
      );
      return BrandModel.listFromJson(response.data);
    } catch (error) {
      throw ApiClient.mapError(error);
    }
  }

  Future<List<HomeCategoryModel>> getCategories() async {
    try {
      final response = await ApiClient.create().get<dynamic>(
        '/Products/categories',
      );
      return HomeCategoryModel.listFromJson(response.data);
    } catch (error) {
      throw ApiClient.mapError(error);
    }
  }
}

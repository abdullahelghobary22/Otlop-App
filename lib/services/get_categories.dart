import 'package:otlop_app/models/home_category_model.dart';
import 'package:otlop_app/services/products_service.dart';

Future<List<HomeCategoryModel>> getCategories() {
  return const ProductsService().getCategories();
}

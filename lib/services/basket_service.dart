import 'package:otlop_app/models/basket_model.dart';
import 'package:otlop_app/services/api_client.dart';

class BasketService {
  const BasketService();

  void _requireLogin() {
    if (!ApiClient.isLoggedIn) {
      throw const ApiException('Please log in first to use your cart.');
    }
  }

  Future<BasketModel> getBasket() async {
    _requireLogin();
    try {
      final response = await ApiClient.create().get<dynamic>('/Basket');
      return BasketModel.fromJson(response.data);
    } catch (error) {
      final mapped = ApiClient.mapError(error);
      // The API returns 404 when the user has no basket yet; that is an
      // empty cart, not an error.
      if (mapped.statusCode == 404) return BasketModel.empty;
      throw mapped;
    }
  }

  Future<BasketModel> addItem({
    required int productId,
    int quantity = 1,
  }) async {
    _requireLogin();
    try {
      final response = await ApiClient.create().post<dynamic>(
        '/Basket',
        data: {'productId': productId, 'quantity': quantity},
      );
      return BasketModel.fromJson(response.data);
    } catch (error) {
      throw ApiClient.mapError(error);
    }
  }

  Future<void> clearBasket() async {
    _requireLogin();
    try {
      await ApiClient.create().delete<dynamic>('/Basket');
    } catch (error) {
      throw ApiClient.mapError(error);
    }
  }

  /// The API has no per-item update/remove endpoint, only add and clear-all.
  /// To set an exact quantity (or remove one item) we clear the basket and
  /// re-add the remaining items with their quantities.
  Future<BasketModel> setItemQuantity({
    required BasketModel basket,
    required int productId,
    required int quantity,
  }) async {
    final remaining = [
      for (final item in basket.items)
        if (item.id != productId)
          item
        else if (quantity > 0)
          item.copyWith(quantity: quantity),
    ];
    await clearBasket();
    var result = BasketModel.empty;
    for (final item in remaining) {
      result = await addItem(productId: item.id, quantity: item.quantity);
    }
    return result;
  }
}

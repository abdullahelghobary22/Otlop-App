import 'package:otlop_app/models/address_model.dart';
import 'package:otlop_app/models/order_model.dart';
import 'package:otlop_app/services/api_client.dart';

class OrdersService {
  const OrdersService();

  void _requireLogin() {
    if (!ApiClient.isLoggedIn) {
      throw const ApiException('Please log in first to see your orders.');
    }
  }

  Future<List<DeliveryMethodModel>> getDeliveryMethods() async {
    try {
      final response = await ApiClient.create().get<dynamic>(
        '/Orders/DeliverMethods',
      );
      return DeliveryMethodModel.listFromJson(response.data);
    } catch (error) {
      throw ApiClient.mapError(error);
    }
  }

  Future<OrderModel> createOrder({
    required int deliveryMethodId,
    required AddressModel shippingAddress,
  }) async {
    _requireLogin();
    try {
      final response = await ApiClient.create().post<dynamic>(
        '/Orders',
        data: {
          'deliverMethodID': deliveryMethodId,
          'shippingAddress': shippingAddress.toJson(),
        },
      );
      return OrderModel.fromJson(response.data);
    } catch (error) {
      throw ApiClient.mapError(error);
    }
  }

  Future<List<OrderModel>> getOrders() async {
    _requireLogin();
    try {
      final response = await ApiClient.create().get<dynamic>('/Orders');
      return OrderModel.listFromJson(response.data);
    } catch (error) {
      throw ApiClient.mapError(error);
    }
  }

  Future<OrderModel> getOrder(int orderId) async {
    _requireLogin();
    try {
      final response = await ApiClient.create().get<dynamic>(
        '/Orders/$orderId',
      );
      return OrderModel.fromJson(response.data);
    } catch (error) {
      throw ApiClient.mapError(error);
    }
  }
}

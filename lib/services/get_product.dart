import 'package:dio/dio.dart';
import 'package:otlop_app/services/api_client.dart';

Future<Response<dynamic>> getProduct() {
  return ApiClient.create().get<dynamic>('/Products');
}

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();

  static const String baseUrl = 'https://talabat639.runasp.net/api';

  static String? _token;
  static String? _displayName;
  static String? _email;

  static String? get token => _token;
  static String? get displayName => _displayName;
  static String? get email => _email;
  static bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  static Dio create() {
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          'Content-Type': 'application/json',
          if (isLoggedIn) 'Authorization': 'Bearer $_token',
        },
      ),
    );
  }

  static Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    _displayName = prefs.getString('display_name');
    _email = prefs.getString('email');
  }

  static Future<void> saveSession({
    required String token,
    required String displayName,
    required String email,
    required bool remember,
  }) async {
    _token = token;
    _displayName = displayName;
    _email = email;
    final prefs = await SharedPreferences.getInstance();
    if (remember) {
      await prefs.setString('auth_token', token);
      await prefs.setString('display_name', displayName);
      await prefs.setString('email', email);
    } else {
      await prefs.remove('auth_token');
      await prefs.remove('display_name');
      await prefs.remove('email');
    }
  }

  static Future<void> clearSession() async {
    _token = null;
    _displayName = null;
    _email = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('display_name');
    await prefs.remove('email');
  }

  static ApiException mapError(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final message = data['message'];
        if (message is String && message.isNotEmpty) {
          return ApiException(message, statusCode: error.response?.statusCode);
        }
        final errors = data['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final first = errors.values.first;
          if (first is List && first.isNotEmpty) {
            return ApiException(
              first.first.toString(),
              statusCode: error.response?.statusCode,
            );
          }
        }
        final title = data['title'];
        if (title is String && title.isNotEmpty) {
          return ApiException(title, statusCode: error.response?.statusCode);
        }
      }
      if (error.response?.statusCode == 401) {
        return const ApiException(
          'Please log in first.',
          statusCode: 401,
        );
      }
      return ApiException(
        'Could not reach the server. Check your connection and try again.',
        statusCode: error.response?.statusCode,
      );
    }
    return const ApiException('Something went wrong. Please try again.');
  }
}

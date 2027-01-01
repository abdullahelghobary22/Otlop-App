import 'package:otlop_app/models/user_model.dart';
import 'package:otlop_app/services/api_client.dart';

class AuthService {
  const AuthService();

  Future<UserModel> login({
    required String email,
    required String password,
    bool remember = true,
  }) async {
    try {
      final response = await ApiClient.create().post<dynamic>(
        '/Account/Login',
        data: {'email': email.trim(), 'password': password},
      );
      final user = UserModel.fromJson(response.data);
      await ApiClient.saveSession(
        token: user.token,
        displayName: user.displayName,
        email: user.email,
        remember: remember,
      );
      return user;
    } catch (error) {
      throw ApiClient.mapError(error);
    }
  }

  Future<UserModel> register({
    required String displayName,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    try {
      final response = await ApiClient.create().post<dynamic>(
        '/Account/Register',
        data: {
          'displayName': displayName.trim(),
          'email': email.trim(),
          'phoneNumber': phoneNumber.trim(),
          'password': password,
        },
      );
      final user = UserModel.fromJson(response.data);
      await ApiClient.saveSession(
        token: user.token,
        displayName: user.displayName,
        email: user.email,
        remember: true,
      );
      return user;
    } catch (error) {
      throw ApiClient.mapError(error);
    }
  }
}

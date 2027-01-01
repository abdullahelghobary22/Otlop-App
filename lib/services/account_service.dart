import 'package:otlop_app/models/address_model.dart';
import 'package:otlop_app/models/user_model.dart';
import 'package:otlop_app/services/api_client.dart';

class AccountService {
  const AccountService();

  void _requireLogin() {
    if (!ApiClient.isLoggedIn) {
      throw const ApiException('Please log in first.');
    }
  }

  Future<UserModel> getCurrentUser() async {
    _requireLogin();
    try {
      final response = await ApiClient.create().get<dynamic>('/Account');
      return UserModel.fromJson(response.data);
    } catch (error) {
      throw ApiClient.mapError(error);
    }
  }

  /// Returns null when the account has no saved address yet.
  Future<AddressModel?> getAddress() async {
    _requireLogin();
    try {
      final response = await ApiClient.create().get<dynamic>(
        '/Account/Address',
      );
      final address = AddressModel.fromJson(response.data);
      return address.isComplete ? address : null;
    } catch (error) {
      final mapped = ApiClient.mapError(error);
      if (mapped.statusCode == 404) return null;
      throw mapped;
    }
  }

  Future<AddressModel> updateAddress(AddressModel address) async {
    _requireLogin();
    try {
      final response = await ApiClient.create().put<dynamic>(
        '/Account/Address',
        data: address.toJson(),
      );
      return AddressModel.fromJson(response.data);
    } catch (error) {
      throw ApiClient.mapError(error);
    }
  }
}

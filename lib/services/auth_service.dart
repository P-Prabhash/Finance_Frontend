import '../core/network/api_exception.dart';
import '../config/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/user_model.dart';
import '../core/storage/secure_storage.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();
  final SecureStorageService _storage = SecureStorageService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _apiClient.post(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );

    final data = response is Map ? response['data'] : null;
    if (data is! Map || data['access_token'] is! String ||
        (data['access_token'] as String).isEmpty) {
      throw ApiException(message: 'Unexpected login response.');
    } else {
      final accessToken = data['access_token'] as String;
      final refreshToken = data['refresh_token'];
      await _storage.saveTokens(accessToken: accessToken, refreshToken: refreshToken);

      if (data['user'] != null) {
        final user = UserModel.fromJson(data['user']);
        await _storage.saveUserData(user.email);
      }
    }
    return response;
  }

  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
    String currency = 'INR',
  }) async {
    final response = await _apiClient.post(
      ApiEndpoints.register,
      data: {
        'full_name': fullName,
        'email': email,
        'password': password,
        'currency': currency,
      },
    );
    if (response is! Map<String, dynamic> || response['success'] != true) {
      throw ApiException(message: 'Registration unconfirmed. Check by signing in before retrying.');
    }
    return response;
  }

  Future<void> logout() async {
    final token = await _storage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      try {
        await _apiClient.post(ApiEndpoints.logout);
      } catch (_) {}
    }
    await _storage.clearAll();
  }

  Future<UserModel> getProfile() async {
    final response = await _apiClient.get(ApiEndpoints.profile);
    return UserModel.fromJson(response['data']);
  }

  Future<UserModel> updateProfile({String? fullName, String? currency}) async {
    final response = await _apiClient.put(
      ApiEndpoints.profile,
      data: {
        if (fullName != null) 'full_name': fullName,
        if (currency != null) 'currency': currency,
      },
    );
    return UserModel.fromJson(response['data']);
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    await _apiClient.put(
      ApiEndpoints.changePassword,
      data: {
        'current_password': currentPassword,
        'new_password': newPassword,
      },
    );
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.getAccessToken();
    return token != null && token.isNotEmpty;
  }
}

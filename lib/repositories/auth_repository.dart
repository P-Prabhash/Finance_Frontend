import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthRepository {
  final AuthService _authService = AuthService();

  Future<Map<String, dynamic>> login(String email, String password) =>
      _authService.login(email, password);

  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
  }) =>
      _authService.register(fullName: fullName, email: email, password: password);

  Future<void> logout() => _authService.logout();

  Future<UserModel> getProfile() => _authService.getProfile();

  Future<UserModel> updateProfile({String? fullName, String? currency}) =>
      _authService.updateProfile(fullName: fullName, currency: currency);

  Future<void> changePassword(String currentPassword, String newPassword) =>
      _authService.changePassword(currentPassword, newPassword);

  Future<bool> isLoggedIn() => _authService.isLoggedIn();
}

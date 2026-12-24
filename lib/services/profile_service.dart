import '../models/user_model.dart';
import 'auth_service.dart';

class ProfileService {
  final AuthService _authService = AuthService();

  Future<UserModel> getProfile() => _authService.getProfile();
  Future<UserModel> updateProfile({String? fullName, String? currency}) =>
      _authService.updateProfile(fullName: fullName, currency: currency);
  Future<void> changePassword(String currentPassword, String newPassword) =>
      _authService.changePassword(currentPassword, newPassword);
}

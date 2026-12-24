import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

enum AuthStatus { unauthenticated, authenticating, authenticated, error }

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;

  AuthState({
    required this.status,
    this.user,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService = AuthService();

  AuthNotifier() : super(AuthState(status: AuthStatus.unauthenticated)) {
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    final loggedIn = await _authService.isLoggedIn();
    if (loggedIn) {
      try {
        final user = await _authService.getProfile();
        state = AuthState(status: AuthStatus.authenticated, user: user);
      } catch (_) {
        state = AuthState(status: AuthStatus.unauthenticated);
      }
    } else {
      state = AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> login(String email, String password) async {
    if (state.status == AuthStatus.authenticating) return false;
    return _login(email, password);
  }

  Future<bool> _login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.authenticating);
    try {
      final res = await _authService.login(email, password);
      if (res['data'] != null && res['data']['user'] != null) {
        final user = UserModel.fromJson(res['data']['user']);
        state = AuthState(status: AuthStatus.authenticated, user: user);
      } else {
        final user = await _authService.getProfile();
        state = AuthState(status: AuthStatus.authenticated, user: user);
      }
      return true;
    } catch (e) {
      state = AuthState(status: AuthStatus.error, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (state.status == AuthStatus.authenticating) return false;
    state = state.copyWith(status: AuthStatus.authenticating);
    try {
      await _authService.register(
        fullName: fullName,
        email: email,
        password: password,
      );
      // Auto login after registration
      final signedIn = await _login(email, password);
      if (!signedIn) {
        state = state.copyWith(
          errorMessage: 'Account created. Please sign in. ${state.errorMessage}',
        );
      }
      return signedIn;
    } catch (e) {
      state = AuthState(status: AuthStatus.error, errorMessage: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    state = AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> updateProfile({String? fullName, String? currency}) async {
    try {
      final updatedUser = await _authService.updateProfile(
        fullName: fullName,
        currency: currency,
      );
      state = state.copyWith(user: updatedUser);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

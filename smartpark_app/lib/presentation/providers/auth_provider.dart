import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/security/token_manager.dart';
import '../../core/errors/app_exceptions.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.errorMessage,
    this.isLoading = false,
  });

  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;
  final bool isLoading;

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? errorMessage,
    bool clearError = false,
    bool? isLoading,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isLoading: isLoading ?? this.isLoading,
    );
  }

  static const initial = AuthState(
    status: AuthStatus.unknown,
  );
}

/// Single source of truth for authentication state.
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState.initial) {
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      final valid = await TokenManager.instance.isAccessTokenValid();
      final hasRefresh = await TokenManager.instance.getRefreshToken();

      if (valid || hasRefresh != null) {
        state = state.copyWith(
          status: AuthStatus.authenticated,
          isLoading: false,
        );
      } else {
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          isLoading: false,
        );
      }
    } catch (_) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        isLoading: false,
      );
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );

    try {
      final user = await authRepository.login(
        email: email,
        password: password,
      );

      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        isLoading: false,
        clearError: true,
      );

      return true;
    } on AppException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );

      return false;
    } catch (e) {
      // IMPORTANT:
      // Prevent the login spinner from staying forever if an
      // unexpected exception occurs.
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Login failed. Please try again.',
      );

      return false;
    }
  }

  Future<void> logout() async {
    await authRepository.logout();

    state = const AuthState(
      status: AuthStatus.unauthenticated,
    );
  }
}

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);
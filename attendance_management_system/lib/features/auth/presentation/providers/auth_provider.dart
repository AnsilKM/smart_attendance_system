import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/app_logger.dart';

// ─── Infrastructure Providers ─────────────────────────────────────────────

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  final client = ref.watch(dioClientProvider);
  return AuthRemoteDataSource(client);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final remote = ref.watch(authRemoteDataSourceProvider);
  final storage = ref.watch(storageServiceProvider);
  return AuthRepositoryImpl(remote, storage);
});

// ─── Auth State ───────────────────────────────────────────────────────────

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState {
  final AuthStatus status;
  final UserEntity? user;
  final String? error;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserEntity? user,
    String? error,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error,
    );
  }

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isLoading => status == AuthStatus.loading;
}

// ─── Auth Notifier ────────────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthState()) {
    _checkSession();
  }

  /// Check if user has a saved session on app start
  Future<void> _checkSession() async {
    AppLogger.info('Initializing AuthNotifier and checking for existing session...');
    final hasSession = await _repository.hasSession();
    if (!hasSession) {
      AppLogger.info('No active session found.');
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return;
    }

    AppLogger.info('Tokens found. Verifying current user structure...');
    // Try to get current user profile
    final result = await _repository.getMe();
    result.fold(
      (error) {
        AppLogger.error('Session restoration failed', error);
        state = state.copyWith(status: AuthStatus.unauthenticated);
      },
      (user) {
        AppLogger.event('User Session Restored', {'userId': user.id, 'email': user.email});
        state = state.copyWith(status: AuthStatus.authenticated, user: user);
      },
    );
  }

  /// Forgot password
  Future<bool> forgotPassword(String email) async {
    final result = await _repository.forgotPassword(email);
    return result.fold((_) => false, (_) => true);
  }

  /// Login
  Future<bool> login({required String email, required String password}) async {
    AppLogger.info('Attempting login for email: $email');
    state = state.copyWith(status: AuthStatus.loading, error: null);

    final result = await _repository.login(email: email, password: password);

    return result.fold(
      (error) {
        AppLogger.warning('Login failed for email: $email. Reason: $error');
        state = state.copyWith(status: AuthStatus.error, error: error);
        return false;
      },
      (authResult) {
        AppLogger.event('User Logged In', {'userId': authResult.user.id, 'email': authResult.user.email});
        state = AuthState(
          status: AuthStatus.authenticated,
          user: authResult.user,
        );
        return true;
      },
    );
  }

  /// Register
  Future<bool> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    String? companyName,
    String? department,
    String? designation,
    String role = 'EMPLOYEE',
  }) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);

    final result = await _repository.register(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      companyName: companyName,
      department: department,
      designation: designation,
      role: role,
    );

    return result.fold(
      (error) {
        state = state.copyWith(status: AuthStatus.error, error: error);
        return false;
      },
      (authResult) {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: authResult.user,
        );
        return true;
      },
    );
  }

  /// Logout
  Future<void> logout() async {
    AppLogger.event('User Logged Out Initiated');
    state = state.copyWith(status: AuthStatus.loading);
    await _repository.logout();
    AppLogger.info('Local session cleared entirely.');
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Change password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);

    final result = await _repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );

    return result.fold(
      (error) {
        state = state.copyWith(status: AuthStatus.error, error: error);
        return false;
      },
      (_) {
        state = const AuthState(status: AuthStatus.unauthenticated);
        return true;
      },
    );
  }

  /// Update Profile
  Future<bool> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? department,
    String? designation,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, error: null);

    final result = await _repository.updateProfile(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      department: department,
      designation: designation,
    );

    return result.fold(
      (error) {
        state = state.copyWith(status: AuthStatus.error, error: error);
        return false;
      },
      (user) {
        state = state.copyWith(status: AuthStatus.authenticated, user: user);
        return true;
      },
    );
  }

  /// Refresh current user profile
  Future<void> getProfile() async {
    final result = await _repository.getMe();
    result.fold(
      (error) => state = state.copyWith(error: error),
      (user) => state = state.copyWith(user: user),
    );
  }

  /// Clear error
  void clearError() {
    if (state.error != null) {
      state = state.copyWith(
        status: state.user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated,
        error: null,
      );
    }
  }
}

// ─── Provider ────────────────────────────────────────────────────────────

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});

/// Convenience provider to get current user (throws if not authenticated)
final currentUserProvider = Provider<UserEntity?>((ref) {
  return ref.watch(authProvider).user;
});

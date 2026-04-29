import 'package:dartz/dartz.dart';
import '../entities/user_entity.dart';

/// Auth repository contract — implemented in data layer
abstract class AuthRepository {
  /// Login with email & password → returns [UserEntity] + tokens
  Future<Either<String, AuthResult>> login({
    required String email,
    required String password,
  });

  /// Request password reset
  Future<Either<String, void>> forgotPassword(String email);

  /// Register a new user
  Future<Either<String, AuthResult>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String phone,
    String? companyName,
    String? department,
    String? designation,
    String role,
  });

  /// Refresh access token
  Future<Either<String, AuthResult>> refreshToken(String refreshToken);

  /// Logout
  Future<Either<String, void>> logout();

  /// Get current authenticated user
  Future<Either<String, UserEntity>> getMe();

  /// Change password
  Future<Either<String, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Update user profile
  Future<Either<String, UserEntity>> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? department,
    String? designation,
  });

  /// Check if user has a valid session
  Future<bool> hasSession();
}

/// Holds auth tokens alongside user entity
class AuthResult {
  final UserEntity user;
  final String accessToken;
  final String refreshToken;

  const AuthResult({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });
}

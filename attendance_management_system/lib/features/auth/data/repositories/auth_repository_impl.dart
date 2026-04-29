import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';
import '../../../../core/utils/storage_service.dart';

/// Concrete implementation of AuthRepository
/// Coordinates remote datasource + local storage
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final StorageService _storage;

  AuthRepositoryImpl(this._remote, this._storage);

  @override
  Future<Either<String, AuthResult>> login({
    required String email,
    required String password,
  }) async {
    return _executeAuth(() => _remote.login(email: email, password: password));
  }

  @override
  Future<Either<String, void>> forgotPassword(String email) async {
    try {
      await _remote.forgotPassword(email);
      return const Right(null);
    } on DioException catch (e) {
      return Left(_mapDioError(e));
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, AuthResult>> register({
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
    return _executeAuth(() => _remote.register(
          email: email,
          password: password,
          firstName: firstName,
          lastName: lastName,
          phone: phone,
          companyName: companyName,
          department: department,
          designation: designation,
          role: role,
        ));
  }

  @override
  Future<Either<String, AuthResult>> refreshToken(String refreshToken) async {
    return _executeAuth(() => _remote.refreshToken(refreshToken));
  }

  @override
  Future<Either<String, void>> logout() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      await _remote.logout(refreshToken);
    } catch (_) {
      // Proceed with local logout even if API fails
    } finally {
      await _storage.clearAll();
    }
    return const Right(null);
  }

  @override
  Future<Either<String, UserEntity>> getMe() async {
    try {
      final user = await _remote.getMe();
      await _storage.saveUser(user.toJson());
      return Right(user);
    } on DioException catch (e) {
      return Left(_mapDioError(e));
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _remote.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      await _storage.clearTokens();
      return const Right(null);
    } on DioException catch (e) {
      return Left(_mapDioError(e));
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, UserEntity>> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? department,
    String? designation,
  }) async {
    try {
      final user = await _remote.updateProfile({
        if (firstName != null) 'firstName': firstName,
        if (lastName != null) 'lastName': lastName,
        if (phone != null) 'phone': phone,
        if (department != null) 'department': department,
        if (designation != null) 'designation': designation,
      });
      await _storage.saveUser(user.toJson());
      return Right(user);
    } on DioException catch (e) {
      return Left(_mapDioError(e));
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<bool> hasSession() async {
    return _storage.hasValidTokens();
  }

  // ─── Private Helpers ─────────────────────────────────────────────────

  Future<Either<String, AuthResult>> _executeAuth(
    Future<Map<String, dynamic>> Function() call,
  ) async {
    try {
      final result = await call();
      final user = result['user'] as UserModel;
      final accessToken = result['accessToken'] as String;
      final refreshToken = result['refreshToken'] as String;

      // Persist tokens + user
      await _storage.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
      await _storage.saveUser(user.toJson());

      return Right(AuthResult(
        user: user,
        accessToken: accessToken,
        refreshToken: refreshToken,
      ));
    } on DioException catch (e) {
      return Left(_mapDioError(e));
    } catch (e) {
      return Left('An unexpected error occurred. Please try again.');
    }
  }

  String _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return 'Connection timed out. Please check your internet.';
      case DioExceptionType.connectionError:
        return 'Cannot connect to server. Check your network connection.';
      case DioExceptionType.badResponse:
        final message = e.response?.data?['message'];
        return message is String ? message : 'Server error. Please try again.';
      default:
        return 'Network error. Please try again.';
    }
  }
}

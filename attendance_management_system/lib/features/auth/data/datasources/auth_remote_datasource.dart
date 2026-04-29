import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/user_model.dart';

/// Remote data source — all API calls for auth
class AuthRemoteDataSource {
  final DioClient _client;

  AuthRemoteDataSource(this._client);

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );
    return _parseAuthResponse(response.data);
  }

  Future<void> forgotPassword(String email) async {
    await _client.post(
      '/auth/forgot-password',
      data: {'email': email},
    );
  }

  Future<Map<String, dynamic>> register({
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
    final response = await _client.post(
      ApiConstants.register,
      data: {
        'email': email,
        'password': password,
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        if (companyName != null) 'companyName': companyName,
        if (department != null) 'department': department,
        if (designation != null) 'designation': designation,
        'role': role,
      },
    );
    return _parseAuthResponse(response.data);
  }

  Future<Map<String, dynamic>> refreshToken(String refreshToken) async {
    final response = await _client.post(
      ApiConstants.refresh,
      data: {'refreshToken': refreshToken},
    );
    return _parseAuthResponse(response.data);
  }

  Future<void> logout(String? refreshToken) async {
    await _client.post(
      ApiConstants.logout,
      data: {'refreshToken': refreshToken},
    );
  }

  Future<UserModel> getMe() async {
    final response = await _client.get(ApiConstants.me);
    final data = response.data['data']['user'] as Map<String, dynamic>;
    return UserModel.fromJson(data);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _client.patch(
      ApiConstants.changePassword,
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }

  Future<UserModel> updateProfile(Map<String, dynamic> updateData) async {
    final response = await _client.patch(
      ApiConstants.updateProfile,
      data: updateData,
    );
    final data = response.data['data']['user'] as Map<String, dynamic>;
    return UserModel.fromJson(data);
  }

  // ── Helper ──────────────────────────────────────────────────────────
  Map<String, dynamic> _parseAuthResponse(dynamic responseData) {
    final data = responseData['data'] as Map<String, dynamic>;
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    return {
      'user': user,
      'accessToken': data['accessToken'] as String,
      'refreshToken': data['refreshToken'] as String,
    };
  }
}

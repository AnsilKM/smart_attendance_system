import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';
import '../constants/app_constants.dart';

/// Unified storage service wrapping SecureStorage (tokens) and Hive (general data)
class StorageService {
  final FlutterSecureStorage _secureStorage;

  StorageService()
      : _secureStorage = const FlutterSecureStorage(
          aOptions: AndroidOptions(encryptedSharedPreferences: true),
          iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
        );

  // ─── Secure Storage (Tokens) ─────────────────────────────────────────

  Future<void> saveAccessToken(String token) async {
    await _secureStorage.write(key: AppConstants.accessTokenKey, value: token);
  }

  Future<String?> getAccessToken() async {
    return _secureStorage.read(key: AppConstants.accessTokenKey);
  }

  Future<void> saveRefreshToken(String token) async {
    await _secureStorage.write(key: AppConstants.refreshTokenKey, value: token);
  }

  Future<String?> getRefreshToken() async {
    return _secureStorage.read(key: AppConstants.refreshTokenKey);
  }

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      saveAccessToken(accessToken),
      saveRefreshToken(refreshToken),
    ]);
  }

  Future<void> clearTokens() async {
    await Future.wait([
      _secureStorage.delete(key: AppConstants.accessTokenKey),
      _secureStorage.delete(key: AppConstants.refreshTokenKey),
    ]);
  }

  Future<bool> hasValidTokens() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  // ─── Hive Storage (General Data) ─────────────────────────────────────

  Future<void> saveJson(String boxName, String key, Map<String, dynamic> data) async {
    final box = await Hive.openBox<String>(boxName);
    await box.put(key, jsonEncode(data));
  }

  Future<Map<String, dynamic>?> getJson(String boxName, String key) async {
    final box = await Hive.openBox<String>(boxName);
    final value = box.get(key);
    if (value == null) return null;
    return jsonDecode(value) as Map<String, dynamic>;
  }

  Future<void> saveList(String boxName, String key, List<Map<String, dynamic>> data) async {
    final box = await Hive.openBox<String>(boxName);
    await box.put(key, jsonEncode(data));
  }

  Future<List<Map<String, dynamic>>?> getList(String boxName, String key) async {
    final box = await Hive.openBox<String>(boxName);
    final value = box.get(key);
    if (value == null) return null;
    final decoded = jsonDecode(value) as List;
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<void> remove(String boxName, String key) async {
    final box = await Hive.openBox<String>(boxName);
    await box.delete(key);
  }

  Future<void> clearBox(String boxName) async {
    final box = await Hive.openBox<String>(boxName);
    await box.clear();
  }

  /// Save user profile locally
  Future<void> saveUser(Map<String, dynamic> user) async {
    await saveJson(AppConstants.userBox, AppConstants.userDataKey, user);
  }

  /// Get cached user profile
  Future<Map<String, dynamic>?> getUser() async {
    return getJson(AppConstants.userBox, AppConstants.userDataKey);
  }

  /// Add item to offline sync queue
  Future<void> addOfflineSyncItem(String endpoint, Map<String, dynamic> data) async {
    final list = await getList(AppConstants.attendanceBox, 'offline_sync_queue') ?? [];
    list.add({
      'endpoint': endpoint,
      'data': data,
      'timestamp': DateTime.now().toIso8601String(),
    });
    await saveList(AppConstants.attendanceBox, 'offline_sync_queue', list);
  }

  /// Get pending offline sync items
  Future<List<Map<String, dynamic>>> getOfflineSyncQueue() async {
    return await getList(AppConstants.attendanceBox, 'offline_sync_queue') ?? [];
  }

  /// Clear the offline sync queue
  Future<void> clearOfflineSyncQueue() async {
    await remove(AppConstants.attendanceBox, 'offline_sync_queue');
  }

  /// Clear all user data (logout)
  Future<void> clearAll() async {
    await clearTokens();
    await clearBox(AppConstants.userBox);
    await clearBox(AppConstants.attendanceBox);
    await clearBox(AppConstants.settingsBox);
  }
}

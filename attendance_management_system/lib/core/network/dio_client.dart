import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/api_constants.dart';
import '../utils/storage_service.dart';

/// Dio HTTP client with JWT auth interceptor and token refresh logic
class DioClient {
  late final Dio _dio;
  late final Dio _refreshDio; // Separate instance to avoid interceptor loops
  final StorageService _storage;
  bool _isRefreshing = false;
  final List<void Function(String)> _refreshQueue = [];

  DioClient(this._storage) {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(milliseconds: ApiConstants.connectTimeout),
      receiveTimeout: const Duration(milliseconds: ApiConstants.receiveTimeout),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    ));

    // Separate Dio for refresh (no auth interceptor)
    _refreshDio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(milliseconds: ApiConstants.connectTimeout),
      receiveTimeout: const Duration(milliseconds: ApiConstants.receiveTimeout),
    ));

    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onError: _onError,
      ),
    );

    // Logging interceptor for main API calls
    _dio.interceptors.add(LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      responseBody: true,
      error: true,
    ));

    // Logging interceptor for explicit refresh calls
    _refreshDio.interceptors.add(LogInterceptor(
      request: true,
      requestBody: true,
      responseBody: true,
      error: true,
    ));
  }

  // ── Attach token to every request ──────────────────────────────────────
  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  // ── Handle 401 → Refresh token → Retry ────────────────────────────────
  Future<void> _onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    final failedRequest = err.requestOptions;

    // Don't retry refresh or login endpoints
    if (failedRequest.path.contains('/auth/refresh') ||
        failedRequest.path.contains('/auth/login')) {
      return handler.next(err);
    }

    if (_isRefreshing) {
      // Queue this request until refresh completes
      _refreshQueue.add((newToken) async {
        failedRequest.headers['Authorization'] = 'Bearer $newToken';
        try {
          final response = await _dio.fetch(failedRequest);
          handler.resolve(response);
        } catch (e) {
          handler.next(err);
        }
      });
      return;
    }

    _isRefreshing = true;

    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null) {
        await _storage.clearAll();
        return handler.next(err);
      }

      final response = await _refreshDio.post(
        ApiConstants.refresh,
        data: {'refreshToken': refreshToken},
      );

      final newAccessToken = response.data['data']['accessToken'] as String;
      final newRefreshToken = response.data['data']['refreshToken'] as String;

      await _storage.saveTokens(
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
      );

      // Process queued requests
      for (final callback in _refreshQueue) {
        callback(newAccessToken);
      }
      _refreshQueue.clear();

      // Retry original request
      failedRequest.headers['Authorization'] = 'Bearer $newAccessToken';
      final retried = await _dio.fetch(failedRequest);
      handler.resolve(retried);
    } catch (_) {
      await _storage.clearAll();
      _refreshQueue.clear();
      handler.next(err);
    } finally {
      _isRefreshing = false;
    }
  }

  // ── HTTP Methods ───────────────────────────────────────────────────────

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _dio.get<T>(path, queryParameters: queryParameters, options: options);

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) =>
      _dio.post<T>(path, data: data, queryParameters: queryParameters, options: options);

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Options? options,
  }) =>
      _dio.put<T>(path, data: data, options: options);

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Options? options,
  }) =>
      _dio.patch<T>(path, data: data, options: options);

  Future<Response<T>> delete<T>(String path, {Options? options}) =>
      _dio.delete<T>(path, options: options);
}

// ── Riverpod Providers ────────────────────────────────────────────────────

final storageServiceProvider = Provider<StorageService>((ref) => StorageService());

final dioClientProvider = Provider<DioClient>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return DioClient(storage);
});

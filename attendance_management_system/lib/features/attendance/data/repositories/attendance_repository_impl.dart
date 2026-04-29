import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_remote_datasource.dart';

import '../../../../core/utils/storage_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/app_logger.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceRemoteDataSource _remote;
  final StorageService _storage;

  AttendanceRepositoryImpl(this._remote, this._storage);

  @override
  Future<Either<String, AttendanceEntity>> getTodayStatus() async {
    try {
      final record = await _remote.getTodayStatus();
      return Right(record);
    } on DioException catch (e) {
      return Left(_mapDioError(e));
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, AttendanceEntity>> checkIn({
    required double lat,
    required double lng,
    required bool faceVerified,
  }) async {
    try {
      final record = await _remote.checkIn(
        lat: lat,
        lng: lng,
        faceVerified: faceVerified,
      );
      return Right(record);
    } on DioException catch (e) {
      if (_isNetworkError(e)) {
        AppLogger.warning('Network unreachable. Caching check-in offline.');
        await _storage.addOfflineSyncItem(ApiConstants.checkIn, {
          'lat': lat,
          'lng': lng,
          'faceVerified': faceVerified,
          'offlineTimestamp': DateTime.now().toIso8601String(),
        });
        return const Left('Offline: Check-in saved securely and will sync when connected.');
      }
      return Left(_mapDioError(e));
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, AttendanceEntity>> checkOut({
    required double lat,
    required double lng,
  }) async {
    try {
      final record = await _remote.checkOut(lat: lat, lng: lng);
      return Right(record);
    } on DioException catch (e) {
      if (_isNetworkError(e)) {
         AppLogger.warning('Network unreachable. Caching check-out offline.');
        await _storage.addOfflineSyncItem(ApiConstants.checkOut, {
          'lat': lat,
          'lng': lng,
          'offlineTimestamp': DateTime.now().toIso8601String(),
        });
        return const Left('Offline: Check-out saved securely and will sync when connected.');
      }
      return Left(_mapDioError(e));
    } catch (e) {
      return Left(e.toString());
    }
  }

  /// Synchronize offline records to the backend when connection is restored
  @override
  Future<void> syncOfflineData() async {
    final queue = await _storage.getOfflineSyncQueue();
    if (queue.isEmpty) {
      return;
    }

    AppLogger.event('Offline Sync Triggered', {'pendingItems': queue.length});
    List<Map<String, dynamic>> failedSyncs = [];

    for (final item in queue) {
      try {
        final endpoint = item['endpoint'] as String;
        final data = item['data'] as Map<String, dynamic>;
        
        AppLogger.info('Attempting to sync background data: $endpoint');
        // Push to server
        if (endpoint == ApiConstants.checkIn) {
          await _remote.checkIn(
            lat: data['lat'],
            lng: data['lng'],
            faceVerified: data['faceVerified'] ?? false,
          );
        } else if (endpoint == ApiConstants.checkOut) {
          await _remote.checkOut(
            lat: data['lat'],
            lng: data['lng'],
          );
        }
        AppLogger.info('Successfully synced $endpoint to server.');
      } catch (e) {
        AppLogger.warning('Sync failed for item. Keeping in queue.');
        // If it fails again (e.g. still offline), keep it in the queue
        failedSyncs.add(item);
      }
    }

    // Refresh queue with only the failed items (if any)
    await _storage.clearOfflineSyncQueue();
    for (final item in failedSyncs) {
      await _storage.addOfflineSyncItem(item['endpoint'], item['data']);
    }
    
    if (failedSyncs.isEmpty) {
      AppLogger.info('All offline records synchronized successfully.');
    }
  }

  bool _isNetworkError(DioException e) {
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.connectionError;
  }

  @override
  Future<Either<String, List<AttendanceEntity>>> getHistory({
    int limit = 30,
    int skip = 0,
  }) async {
    try {
      final list = await _remote.getHistory(limit: limit, skip: skip);
      return Right(list);
    } on DioException catch (e) {
      return Left(_mapDioError(e));
    } catch (e) {
      return Left(e.toString());
    }
  }

  String _mapDioError(DioException e) {
    if (e.response?.data?['message'] != null) {
      return e.response!.data['message'];
    }
    return 'Network error. Please try again.';
  }
}

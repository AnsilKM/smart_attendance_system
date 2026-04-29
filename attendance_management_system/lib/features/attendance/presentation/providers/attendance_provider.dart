import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../data/datasources/attendance_remote_datasource.dart';
import '../../data/repositories/attendance_repository_impl.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/app_logger.dart';


// ─── Providers ───────────────────────────────────────────────────────────

final attendanceRemoteDataSourceProvider = Provider<AttendanceRemoteDataSource>((ref) {
  final client = ref.watch(dioClientProvider);
  return AttendanceRemoteDataSource(client);
});

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  final remote = ref.watch(attendanceRemoteDataSourceProvider);
  final storage = ref.watch(storageServiceProvider);
  return AttendanceRepositoryImpl(remote, storage);
});

// ─── Attendance State ─────────────────────────────────────────────────────

enum AttendanceFlowStatus { idle, loading, success, error }

class AttendanceState {
  final AttendanceFlowStatus status;
  final AttendanceEntity? todayRecord;
  final List<AttendanceEntity> history;
  final String? error;
  final Position? currentPosition;
  final String? currentAddress;

  const AttendanceState({
    this.status = AttendanceFlowStatus.idle,
    this.todayRecord,
    this.history = const [],
    this.error,
    this.currentPosition,
    this.currentAddress,
  });

  AttendanceState copyWith({
    AttendanceFlowStatus? status,
    AttendanceEntity? todayRecord,
    List<AttendanceEntity>? history,
    String? error,
    Position? currentPosition,
    String? currentAddress,
  }) {
    return AttendanceState(
      status: status ?? this.status,
      todayRecord: todayRecord ?? this.todayRecord,
      history: history ?? this.history,
      error: error,
      currentPosition: currentPosition ?? this.currentPosition,
      currentAddress: currentAddress ?? this.currentAddress,
    );
  }

  bool get isLoading => status == AttendanceFlowStatus.loading;
}

// ─── Attendance Notifier ──────────────────────────────────────────────────

class AttendanceNotifier extends StateNotifier<AttendanceState> {
  final AttendanceRepository _repository;

  AttendanceNotifier(this._repository) : super(const AttendanceState()) {
    getTodayStatus();
    updateCurrentPosition();
  }

  /// Update current GPS position and Address for the map
  Future<void> updateCurrentPosition() async {
    try {
      final position = await _getCurrentPosition();
      state = state.copyWith(currentPosition: position);
      
      // Reverse Geocoding
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
        if (placemarks.isNotEmpty) {
          final p = placemarks.first;
          final address = '${p.name}, ${p.subLocality}, ${p.locality}';
          state = state.copyWith(currentAddress: address);
        }
      } catch (e) {
        AppLogger.error('Geocoding failed', e);
      }
    } catch (e) {
      AppLogger.error('Failed to update position', e);
      // If error is about service disabled, we can show it in state
      if (e.toString().contains('disabled')) {
         state = state.copyWith(error: 'Location services are disabled. Please turn them on.');
      }
    }
  }

  /// Get current status
  Future<void> getTodayStatus() async {
    state = state.copyWith(status: AttendanceFlowStatus.loading);

    try {
      await _repository.syncOfflineData();
    } catch (_) {}

    final result = await _repository.getTodayStatus();
    result.fold(
      (error) => state = state.copyWith(status: AttendanceFlowStatus.error, error: error),
      (record) => state = state.copyWith(status: AttendanceFlowStatus.idle, todayRecord: record),
    );
    getHistory();
  }

  /// Get attendance history
  Future<void> getHistory({int limit = 30}) async {
    final result = await _repository.getHistory(limit: limit);
    result.fold(
      (error) => null,
      (list) => state = state.copyWith(history: list),
    );
  }

  /// Handle Check-In
  Future<bool> checkIn({required bool faceVerified}) async {
    state = state.copyWith(status: AttendanceFlowStatus.loading, error: null);

    try {
      final position = await _getCurrentPosition();
      state = state.copyWith(currentPosition: position);
      
      final result = await _repository.checkIn(
        lat: position.latitude,
        lng: position.longitude,
        faceVerified: faceVerified,
      );

      return result.fold(
        (error) {
          state = state.copyWith(status: AttendanceFlowStatus.error, error: error);
          return false;
        },
        (record) {
          state = state.copyWith(status: AttendanceFlowStatus.success, todayRecord: record);
          return true;
        },
      );
    } catch (e) {
      state = state.copyWith(status: AttendanceFlowStatus.error, error: e.toString());
      return false;
    }
  }

  /// Handle Check-Out
  Future<bool> checkOut() async {
    state = state.copyWith(status: AttendanceFlowStatus.loading, error: null);

    try {
      final position = await _getCurrentPosition();
      final result = await _repository.checkOut(
        lat: position.latitude,
        lng: position.longitude,
      );

      return result.fold(
        (error) {
          state = state.copyWith(status: AttendanceFlowStatus.error, error: error);
          return false;
        },
        (record) {
          state = state.copyWith(status: AttendanceFlowStatus.success, todayRecord: record);
          return true;
        },
      );
    } catch (e) {
      state = state.copyWith(status: AttendanceFlowStatus.error, error: e.toString());
      return false;
    }
  }

  /// Help user turn on location
  Future<void> requestEnableLocation() async {
    await Geolocator.openLocationSettings();
  }

  /// Helper: GPS Permission & Position
  Future<Position> _getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw 'Location services are disabled.';
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'Location permissions are denied';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw 'Location permissions are permanently denied.';
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }
}

final attendanceProvider = StateNotifierProvider<AttendanceNotifier, AttendanceState>((ref) {
  final repository = ref.watch(attendanceRepositoryProvider);
  return AttendanceNotifier(repository);
});

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../domain/entities/geofence_entity.dart';

class GeofenceState {
  final List<GeofenceEntity> geofences;
  final bool isLoading;
  final String? error;

  const GeofenceState({
    this.geofences = const [],
    this.isLoading = false,
    this.error,
  });

  GeofenceState copyWith({
    List<GeofenceEntity>? geofences,
    bool? isLoading,
    String? error,
  }) {
    return GeofenceState(
      geofences: geofences ?? this.geofences,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class GeofenceNotifier extends StateNotifier<GeofenceState> {
  final DioClient _client;

  GeofenceNotifier(this._client) : super(const GeofenceState()) {
    getGeofences();
  }

  Future<void> getGeofences() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _client.get(ApiConstants.geofences);
      final list = response.data['data'] as List;
      final geofences = list.map((e) => GeofenceModel.fromJson(e)).toList();
      state = state.copyWith(geofences: geofences, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> createGeofence({
    required String name,
    required double lat,
    required double lng,
    required double radius,
    String? address,
    bool isMain = false,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _client.post(
        ApiConstants.geofences,
        data: {
          'name': name,
          'latitude': lat,
          'longitude': lng,
          'radiusMeters': radius,
          'address': address,
          'isActive': true,
          'isMain': isMain,
        },
      );
      await getGeofences();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> deleteGeofence(String id) async {
    try {
      await _client.delete('/admin/geofences/$id');
      await getGeofences();
      return true;
    } catch (e) {
      return false;
    }
  }
}

final geofenceProvider =
    StateNotifierProvider<GeofenceNotifier, GeofenceState>((ref) {
  final client = ref.watch(dioClientProvider);
  return GeofenceNotifier(client);
});

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/attendance_model.dart';

class AttendanceRemoteDataSource {
  final DioClient _client;

  AttendanceRemoteDataSource(this._client);

  Future<AttendanceModel> getTodayStatus() async {
    final response = await _client.get(ApiConstants.attendanceToday);
    return AttendanceModel.fromJson(response.data['data']);
  }

  Future<AttendanceModel> checkIn({
    required double lat,
    required double lng,
    required bool faceVerified,
  }) async {
    final response = await _client.post(
      ApiConstants.checkIn,
      data: {
        'lat': lat,
        'lng': lng,
        'faceVerified': faceVerified,
      },
    );
    return AttendanceModel.fromJson(response.data['data']);
  }

  Future<AttendanceModel> checkOut({
    required double lat,
    required double lng,
  }) async {
    final response = await _client.post(
      ApiConstants.checkOut,
      data: {
        'lat': lat,
        'lng': lng,
      },
    );
    return AttendanceModel.fromJson(response.data['data']);
  }

  Future<List<AttendanceModel>> getHistory({
    int limit = 30,
    int skip = 0,
  }) async {
    final response = await _client.get(
      ApiConstants.attendanceHistory,
      queryParameters: {'limit': limit, 'skip': skip},
    );
    final list = response.data['data'] as List;
    return list.map((e) => AttendanceModel.fromJson(e)).toList();
  }
}

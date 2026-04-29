import 'package:dartz/dartz.dart';
import '../entities/attendance_entity.dart';

abstract class AttendanceRepository {
  Future<Either<String, AttendanceEntity>> getTodayStatus();

  Future<Either<String, AttendanceEntity>> checkIn({
    required double lat,
    required double lng,
    required bool faceVerified,
  });

  Future<Either<String, AttendanceEntity>> checkOut({
    required double lat,
    required double lng,
  });

  Future<Either<String, List<AttendanceEntity>>> getHistory({
    int limit = 30,
    int skip = 0,
  });

  /// Sync locally cached offline records with the server
  Future<void> syncOfflineData();
}

import 'package:equatable/equatable.dart';

class AttendanceEntity extends Equatable {
  final String id;
  final String userId;
  final DateTime date;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String status;
  final double? checkInLat;
  final double? checkInLng;
  final double? checkOutLat;
  final double? checkOutLng;
  final bool faceVerified;
  final bool gpsVerified;
  final double? workingHours;
  final String? notes;

  const AttendanceEntity({
    required this.id,
    required this.userId,
    required this.date,
    this.checkInTime,
    this.checkOutTime,
    required this.status,
    this.checkInLat,
    this.checkInLng,
    this.checkOutLat,
    this.checkOutLng,
    required this.faceVerified,
    required this.gpsVerified,
    this.workingHours,
    this.notes,
  });

  bool get isCheckedIn => checkInTime != null && checkOutTime == null;
  bool get isCheckedOut => checkOutTime != null;

  @override
  List<Object?> get props => [
        id, userId, date, checkInTime, checkOutTime, status,
        checkInLat, checkInLng, checkOutLat, checkOutLng,
        faceVerified, gpsVerified, workingHours, notes,
      ];
}

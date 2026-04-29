import 'package:equatable/equatable.dart';

class LeaveEntity extends Equatable {
  final String id;
  final String userId;
  final String type;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final String status;
  final String? adminNote;
  final DateTime appliedAt;
  final int totalDays;
  final String? employeeName; // Convenient when Admin is reviewing

  const LeaveEntity({
    required this.id,
    required this.userId,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.adminNote,
    required this.appliedAt,
    required this.totalDays,
    this.employeeName,
  });

  bool get isPending => status == 'PENDING';
  bool get isApproved => status == 'APPROVED';
  bool get isRejected => status == 'REJECTED';

  @override
  List<Object?> get props => [
        id, userId, type, startDate, endDate, reason, 
        status, adminNote, appliedAt, totalDays, employeeName
      ];
}

class LeaveModel extends LeaveEntity {
  const LeaveModel({
    required super.id,
    required super.userId,
    required super.type,
    required super.startDate,
    required super.endDate,
    required super.reason,
    required super.status,
    super.adminNote,
    required super.appliedAt,
    required super.totalDays,
    super.employeeName,
  });

  factory LeaveModel.fromJson(Map<String, dynamic> json) {
    String? empName;
    if (json['user'] != null) {
      empName = '${json['user']['firstName']} ${json['user']['lastName']}';
    }

    return LeaveModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      type: json['type'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      reason: json['reason'] as String,
      status: json['status'] as String,
      adminNote: json['adminNote'] as String?,
      appliedAt: DateTime.parse(json['appliedAt'] as String),
      totalDays: json['totalDays'] as int,
      employeeName: empName,
    );
  }
}

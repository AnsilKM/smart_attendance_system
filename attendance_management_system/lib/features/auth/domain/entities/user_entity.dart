import 'package:equatable/equatable.dart';

/// Domain entity — pure data class, no Flutter/JSON dependencies
class UserEntity extends Equatable {
  final String id;
  final String employeeId;
  final String email;
  final String firstName;
  final String lastName;
  final String? phone;
  final String? companyName;
  final String role; // 'ADMIN' | 'EMPLOYEE'
  final String? department;
  final String? designation;
  final DateTime joiningDate;
  final String? faceImagePath;
  final bool isActive;
  final DateTime createdAt;

  const UserEntity({
    required this.id,
    required this.employeeId,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phone,
    this.companyName,
    required this.role,
    this.department,
    this.designation,
    required this.joiningDate,
    this.faceImagePath,
    required this.isActive,
    required this.createdAt,
  });

  String get fullName => '$firstName $lastName';
  bool get isAdmin => role == 'ADMIN';
  bool get hasFaceRegistered => faceImagePath != null && faceImagePath!.isNotEmpty;

  @override
  List<Object?> get props => [
        id, employeeId, email, firstName, lastName,
        phone, companyName, role, department, designation,
        joiningDate, faceImagePath, isActive, createdAt,
      ];
}

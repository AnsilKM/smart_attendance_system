import '../../domain/entities/user_entity.dart';

/// Data model (DTO) — handles JSON serialization
/// Maps directly to API response shape
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.employeeId,
    required super.email,
    required super.firstName,
    required super.lastName,
    super.phone,
    super.companyName,
    required super.role,
    super.department,
    super.designation,
    required super.joiningDate,
    super.faceImagePath,
    required super.isActive,
    required super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      employeeId: json['employeeId'] as String,
      email: json['email'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      phone: json['phone'] as String?,
      companyName: json['companyName'] as String?,
      role: json['role'] as String,
      department: json['department'] as String?,
      designation: json['designation'] as String?,
      joiningDate: DateTime.parse(json['joiningDate'] as String),
      faceImagePath: json['faceImagePath'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employeeId': employeeId,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'companyName': companyName,
      'role': role,
      'department': department,
      'designation': designation,
      'joiningDate': joiningDate.toIso8601String(),
      'faceImagePath': faceImagePath,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Convert domain entity → model (for caching)
  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      employeeId: entity.employeeId,
      email: entity.email,
      firstName: entity.firstName,
      lastName: entity.lastName,
      phone: entity.phone,
      companyName: entity.companyName,
      role: entity.role,
      department: entity.department,
      designation: entity.designation,
      joiningDate: entity.joiningDate,
      faceImagePath: entity.faceImagePath,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
    );
  }
}

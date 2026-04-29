import 'package:equatable/equatable.dart';

class GeofenceEntity extends Equatable {
  final String id;
  final String name;
  final String? address;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final bool isActive;
  final bool isMain;

  const GeofenceEntity({
    required this.id,
    required this.name,
    this.address,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    this.isActive = true,
    this.isMain = false,
  });

  @override
  List<Object?> get props =>
      [id, name, address, latitude, longitude, radiusMeters, isActive, isMain];
}

class GeofenceModel extends GeofenceEntity {
  const GeofenceModel({
    required super.id,
    required super.name,
    super.address,
    required super.latitude,
    required super.longitude,
    required super.radiusMeters,
    super.isActive = true,
    super.isMain = false,
  });

  factory GeofenceModel.fromJson(Map<String, dynamic> json) {
    return GeofenceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      radiusMeters: (json['radiusMeters'] as num).toDouble(),
      isActive: json['isActive'] as bool? ?? true,
      isMain: json['isMain'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'radiusMeters': radiusMeters,
      'isActive': isActive,
      'isMain': isMain,
    };
  }
}

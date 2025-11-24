import 'package:bloodsync/models/hospital_model.dart';

class EmergencyRequestModel {
  final String id;
  final String requesterId;
  final String requesterName;
  final String requesterPhone;
  final String bloodGroup;
  final double latitude;
  final double longitude;
  final String? locationName;
  final DateTime timestamp;
  final String status;
  final List<HospitalModel> nearestHospitals;
  final DateTime createdAt;
  final DateTime updatedAt;

  EmergencyRequestModel({
    required this.id,
    required this.requesterId,
    required this.requesterName,
    required this.requesterPhone,
    required this.bloodGroup,
    required this.latitude,
    required this.longitude,
    this.locationName,
    required this.timestamp,
    required this.status,
    required this.nearestHospitals,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'requesterId': requesterId,
    'requesterName': requesterName,
    'requesterPhone': requesterPhone,
    'bloodGroup': bloodGroup,
    'latitude': latitude,
    'longitude': longitude,
    'locationName': locationName,
    'timestamp': timestamp.toIso8601String(),
    'status': status,
    'nearestHospitals': nearestHospitals.map((h) => h.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory EmergencyRequestModel.fromJson(Map<String, dynamic> json) => EmergencyRequestModel(
    id: json['id'] as String,
    requesterId: json['requesterId'] as String,
    requesterName: json['requesterName'] as String,
    requesterPhone: json['requesterPhone'] as String,
    bloodGroup: json['bloodGroup'] as String,
    latitude: json['latitude'] as double,
    longitude: json['longitude'] as double,
    locationName: json['locationName'] as String?,
    timestamp: DateTime.parse(json['timestamp'] as String),
    status: json['status'] as String,
    nearestHospitals: (json['nearestHospitals'] as List).map((h) => HospitalModel.fromJson(h as Map<String, dynamic>)).toList(),
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );

  EmergencyRequestModel copyWith({
    String? id,
    String? requesterId,
    String? requesterName,
    String? requesterPhone,
    String? bloodGroup,
    double? latitude,
    double? longitude,
    String? locationName,
    DateTime? timestamp,
    String? status,
    List<HospitalModel>? nearestHospitals,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => EmergencyRequestModel(
    id: id ?? this.id,
    requesterId: requesterId ?? this.requesterId,
    requesterName: requesterName ?? this.requesterName,
    requesterPhone: requesterPhone ?? this.requesterPhone,
    bloodGroup: bloodGroup ?? this.bloodGroup,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    locationName: locationName ?? this.locationName,
    timestamp: timestamp ?? this.timestamp,
    status: status ?? this.status,
    nearestHospitals: nearestHospitals ?? this.nearestHospitals,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

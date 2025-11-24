class UserModel {
  final String id;
  final String email;
  final String name;
  final String phone;
  final bool isHospitalStaff;
  final String? hospitalId;
  final String bloodGroup;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.phone,
    required this.isHospitalStaff,
    this.hospitalId,
    required this.bloodGroup,
    this.latitude,
    this.longitude,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'phone': phone,
    'isHospitalStaff': isHospitalStaff,
    'hospitalId': hospitalId,
    'bloodGroup': bloodGroup,
    'latitude': latitude,
    'longitude': longitude,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as String,
    email: json['email'] as String,
    name: json['name'] as String,
    phone: json['phone'] as String,
    isHospitalStaff: json['isHospitalStaff'] as bool,
    hospitalId: json['hospitalId'] as String?,
    bloodGroup: json['bloodGroup'] as String,
    latitude: json['latitude'] as double?,
    longitude: json['longitude'] as double?,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? phone,
    bool? isHospitalStaff,
    String? hospitalId,
    String? bloodGroup,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => UserModel(
    id: id ?? this.id,
    email: email ?? this.email,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    isHospitalStaff: isHospitalStaff ?? this.isHospitalStaff,
    hospitalId: hospitalId ?? this.hospitalId,
    bloodGroup: bloodGroup ?? this.bloodGroup,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

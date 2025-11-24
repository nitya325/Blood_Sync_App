class HospitalModel {
  final String id;
  final String name;
  final String address;
  final String city;
  final double latitude;
  final double longitude;
  final String phone;
  final String email;
  final Map<String, int> bloodInventory;
  final DateTime createdAt;
  final DateTime updatedAt;

  HospitalModel({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.phone,
    required this.email,
    required this.bloodInventory,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'city': city,
    'latitude': latitude,
    'longitude': longitude,
    'phone': phone,
    'email': email,
    'bloodInventory': bloodInventory,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory HospitalModel.fromJson(Map<String, dynamic> json) => HospitalModel(
    id: json['id'] as String,
    name: json['name'] as String,
    address: json['address'] as String,
    city: json['city'] as String,
    latitude: json['latitude'] as double,
    longitude: json['longitude'] as double,
    phone: json['phone'] as String,
    email: json['email'] as String,
    bloodInventory: Map<String, int>.from(json['bloodInventory'] as Map),
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );

  HospitalModel copyWith({
    String? id,
    String? name,
    String? address,
    String? city,
    double? latitude,
    double? longitude,
    String? phone,
    String? email,
    Map<String, int>? bloodInventory,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => HospitalModel(
    id: id ?? this.id,
    name: name ?? this.name,
    address: address ?? this.address,
    city: city ?? this.city,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    bloodInventory: bloodInventory ?? this.bloodInventory,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

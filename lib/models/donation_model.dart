class DonationModel {
  final String id;
  final String donorId;
  final String donorName;
  final String hospitalId;
  final String hospitalName;
  final String bloodGroup;
  final int units;
  final DateTime donationDate;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  DonationModel({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.hospitalId,
    required this.hospitalName,
    required this.bloodGroup,
    required this.units,
    required this.donationDate,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'donorId': donorId,
    'donorName': donorName,
    'hospitalId': hospitalId,
    'hospitalName': hospitalName,
    'bloodGroup': bloodGroup,
    'units': units,
    'donationDate': donationDate.toIso8601String(),
    'status': status,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory DonationModel.fromJson(Map<String, dynamic> json) => DonationModel(
    id: json['id'] as String,
    donorId: json['donorId'] as String,
    donorName: json['donorName'] as String,
    hospitalId: json['hospitalId'] as String,
    hospitalName: json['hospitalName'] as String,
    bloodGroup: json['bloodGroup'] as String,
    units: json['units'] as int,
    donationDate: DateTime.parse(json['donationDate'] as String),
    status: json['status'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );

  DonationModel copyWith({
    String? id,
    String? donorId,
    String? donorName,
    String? hospitalId,
    String? hospitalName,
    String? bloodGroup,
    int? units,
    DateTime? donationDate,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => DonationModel(
    id: id ?? this.id,
    donorId: donorId ?? this.donorId,
    donorName: donorName ?? this.donorName,
    hospitalId: hospitalId ?? this.hospitalId,
    hospitalName: hospitalName ?? this.hospitalName,
    bloodGroup: bloodGroup ?? this.bloodGroup,
    units: units ?? this.units,
    donationDate: donationDate ?? this.donationDate,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

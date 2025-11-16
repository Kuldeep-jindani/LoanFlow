class ApplicantModel {
  final String id;
  final String leadId;
  final bool isPrimary;
  final String fullName;
  final String fatherName;
  final String motherName;
  final String spouseName;
  final String aadharNumber;
  final String panNumber;
  final String mobileNumber;
  final String propertyAddress;
  final String currentAddress;
  final String? itrUsername;
  final String? itrPassword;
  final DateTime createdAt;
  final DateTime updatedAt;

  ApplicantModel({
    required this.id,
    required this.leadId,
    required this.isPrimary,
    required this.fullName,
    required this.fatherName,
    required this.motherName,
    required this.spouseName,
    required this.aadharNumber,
    required this.panNumber,
    required this.mobileNumber,
    required this.propertyAddress,
    required this.currentAddress,
    this.itrUsername,
    this.itrPassword,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'leadId': leadId,
    'isPrimary': isPrimary,
    'fullName': fullName,
    'fatherName': fatherName,
    'motherName': motherName,
    'spouseName': spouseName,
    'aadharNumber': aadharNumber,
    'panNumber': panNumber,
    'mobileNumber': mobileNumber,
    'propertyAddress': propertyAddress,
    'currentAddress': currentAddress,
    'itrUsername': itrUsername,
    'itrPassword': itrPassword,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory ApplicantModel.fromJson(Map<String, dynamic> json) => ApplicantModel(
    id: json['id'] as String,
    leadId: json['leadId'] as String,
    isPrimary: json['isPrimary'] as bool,
    fullName: json['fullName'] as String,
    fatherName: json['fatherName'] as String,
    motherName: json['motherName'] as String,
    spouseName: json['spouseName'] as String,
    aadharNumber: json['aadharNumber'] as String,
    panNumber: json['panNumber'] as String,
    mobileNumber: json['mobileNumber'] as String,
    propertyAddress: json['propertyAddress'] as String,
    currentAddress: json['currentAddress'] as String,
    itrUsername: json['itrUsername'] as String?,
    itrPassword: json['itrPassword'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );

  ApplicantModel copyWith({
    String? id,
    String? leadId,
    bool? isPrimary,
    String? fullName,
    String? fatherName,
    String? motherName,
    String? spouseName,
    String? aadharNumber,
    String? panNumber,
    String? mobileNumber,
    String? propertyAddress,
    String? currentAddress,
    String? itrUsername,
    String? itrPassword,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ApplicantModel(
    id: id ?? this.id,
    leadId: leadId ?? this.leadId,
    isPrimary: isPrimary ?? this.isPrimary,
    fullName: fullName ?? this.fullName,
    fatherName: fatherName ?? this.fatherName,
    motherName: motherName ?? this.motherName,
    spouseName: spouseName ?? this.spouseName,
    aadharNumber: aadharNumber ?? this.aadharNumber,
    panNumber: panNumber ?? this.panNumber,
    mobileNumber: mobileNumber ?? this.mobileNumber,
    propertyAddress: propertyAddress ?? this.propertyAddress,
    currentAddress: currentAddress ?? this.currentAddress,
    itrUsername: itrUsername ?? this.itrUsername,
    itrPassword: itrPassword ?? this.itrPassword,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

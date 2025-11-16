class LeadModel {
  final String id;
  final String createdByUserId;
  final String loanType;
  final String customerType;
  final String stage;
  final String? valuationStatus;
  final double? landValuePerSqft;
  final double? constructionValue;
  final DateTime createdAt;
  final DateTime updatedAt;

  LeadModel({
    required this.id,
    required this.createdByUserId,
    required this.loanType,
    required this.customerType,
    required this.stage,
    this.valuationStatus,
    this.landValuePerSqft,
    this.constructionValue,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdByUserId': createdByUserId,
    'loanType': loanType,
    'customerType': customerType,
    'stage': stage,
    'valuationStatus': valuationStatus,
    'landValuePerSqft': landValuePerSqft,
    'constructionValue': constructionValue,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory LeadModel.fromJson(Map<String, dynamic> json) => LeadModel(
    id: json['id'] as String,
    createdByUserId: json['createdByUserId'] as String,
    loanType: json['loanType'] as String,
    customerType: json['customerType'] as String,
    stage: json['stage'] as String,
    valuationStatus: json['valuationStatus'] as String?,
    landValuePerSqft: json['landValuePerSqft'] != null ? (json['landValuePerSqft'] as num).toDouble() : null,
    constructionValue: json['constructionValue'] != null ? (json['constructionValue'] as num).toDouble() : null,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );

  LeadModel copyWith({
    String? id,
    String? createdByUserId,
    String? loanType,
    String? customerType,
    String? stage,
    String? valuationStatus,
    double? landValuePerSqft,
    double? constructionValue,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => LeadModel(
    id: id ?? this.id,
    createdByUserId: createdByUserId ?? this.createdByUserId,
    loanType: loanType ?? this.loanType,
    customerType: customerType ?? this.customerType,
    stage: stage ?? this.stage,
    valuationStatus: valuationStatus ?? this.valuationStatus,
    landValuePerSqft: landValuePerSqft ?? this.landValuePerSqft,
    constructionValue: constructionValue ?? this.constructionValue,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

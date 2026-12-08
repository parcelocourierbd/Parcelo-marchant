class QuickTechAllDistrictResponse {
  QuickTechAllDistrictResponse({
    this.id,
    this.name,
    this.divisionId,
    this.deliverychargeId,
    this.createdAt,
    this.updatedAt,
  });

  QuickTechAllDistrictResponse.fromJson(Map<String, dynamic> json) {
    id = json['id'] as int?;
    name = json['name'] as String?;
    divisionId = json['division_id']?.toString();
    deliverychargeId = json['deliverycharge_id']?.toString();
    createdAt = json['created_at'] as String?;
    updatedAt = json['updated_at'] as String?;
  }

  int? id;
  String? name;
  String? divisionId;
  String? deliverychargeId;
  String? createdAt;
  String? updatedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'division_id': divisionId,
    'deliverycharge_id': deliverychargeId,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}

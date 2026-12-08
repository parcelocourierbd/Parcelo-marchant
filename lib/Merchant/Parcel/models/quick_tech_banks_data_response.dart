class QuickTechBanksDataResponse {
  QuickTechBanksDataResponse({
    this.id,
    this.name,
    this.createdAt,
    this.updatedAt,
  });

  QuickTechBanksDataResponse.fromJson(Map<String, dynamic> json) {
    id = json['id'] as int?;
    name = json['name'] as String?;
    createdAt = json['created_at'] as String?;
    updatedAt = json['updated_at'] as String?;
  }

  int? id;
  String? name;
  String? createdAt;
  String? updatedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}

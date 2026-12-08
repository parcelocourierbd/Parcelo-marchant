import 'dart:convert';

UnionsModel unionsModelFromJson(String str) =>
    UnionsModel.fromJson(json.decode(str));

String unionsModelToJson(UnionsModel data) => json.encode(data.toJson());

class UnionsModel {
  UnionsModel({
    this.success,
    this.unionList,
  });

  bool? success;
  List<UnionList>? unionList;

  factory UnionsModel.fromJson(Map<String, dynamic> json) => UnionsModel(
    success: json["success"] as bool?,
    unionList: json["union_list"] != null
        ? List<UnionList>.from(
        json["union_list"].map((x) => UnionList.fromJson(x)))
        : null,
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "union_list": unionList?.map((x) => x.toJson()).toList(),
  };
}

class UnionList {
  UnionList({
    this.id,
    this.zonename,
    this.areaId,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  int? id;
  String? zonename;
  String? areaId;
  String? status;
  DateTime? createdAt;
  DateTime? updatedAt;

  factory UnionList.fromJson(Map<String, dynamic> json) => UnionList(
    id: json["id"] as int?,
    zonename: json["zonename"] as String?,
    areaId: json["area_id"] as String?,
    status: json["status"] as String?,
    createdAt: json["created_at"] != null
        ? DateTime.parse(json["created_at"])
        : null,
    updatedAt: json["updated_at"] != null
        ? DateTime.parse(json["updated_at"])
        : null,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "zonename": zonename,
    "area_id": areaId,
    "status": status,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}

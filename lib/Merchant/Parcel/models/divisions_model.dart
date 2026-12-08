// To parse this JSON data, do
//
//     final divisionModel = divisionModelFromJson(jsonString);

import 'dart:convert';

DivisionModel divisionModelFromJson(String str) =>
    DivisionModel.fromJson(json.decode(str));

String divisionModelToJson(DivisionModel data) => json.encode(data.toJson());

class DivisionModel {
  DivisionModel({
    this.success,
    this.divisionList,
  });

  bool? success;
  List<DivisionList>? divisionList;

  factory DivisionModel.fromJson(Map<String, dynamic> json) => DivisionModel(
    success: json["success"],
    divisionList: json["division_list"] == null
        ? null
        : List<DivisionList>.from(
        json["division_list"].map((x) => DivisionList.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "division_list": divisionList == null
        ? null
        : List<dynamic>.from(divisionList!.map((x) => x.toJson())),
  };
}

class DivisionList {
  DivisionList({
    this.id,
    this.name,
    this.divisionId,
    // this.createdAt,
    // this.updatedAt,
  });

  int? id;
  String? name;
  dynamic divisionId;
  // DateTime? createdAt;
  // DateTime? updatedAt;

  factory DivisionList.fromJson(Map<String, dynamic> json) => DivisionList(
    id: json["id"],
    name: json["name"],
    divisionId: json["division_id"],
    // createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    // updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "division_id": divisionId,
    // "created_at": createdAt?.toIso8601String(),
    // "updated_at": updatedAt?.toIso8601String(),
  };
}

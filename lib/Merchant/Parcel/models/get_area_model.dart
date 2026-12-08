// To parse this JSON data, do
//
//     final getAreaModel = getAreaModelFromJson(jsonString);

import 'dart:convert';
import 'package:percelo_merchant/GlobalUtils/data_parser.dart';

GetAreaModel getAreaModelFromJson(String str) =>
    GetAreaModel.fromJson(json.decode(str));

String getAreaModelToJson(GetAreaModel data) => json.encode(data.toJson());

class GetAreaModel {
  GetAreaModel({
    this.success,
    this.areaList,
  });

  bool? success;
  List<AreaList>? areaList;

  factory GetAreaModel.fromJson(Map<String, dynamic> json) => GetAreaModel(
        success: DataParser.toBool(json["success"]),
        areaList: json["area_list"] == null
            ? null
            : List<AreaList>.from(
                json["area_list"].map((x) => AreaList.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "area_list": areaList == null
            ? null
            : List<dynamic>.from(areaList!.map((x) => x.toJson())),
      };
}

class AreaList {
  AreaList({
    this.id,
    this.name,
    this.districtId,
  });

  int? id;
  String? name;
  dynamic districtId;

  factory AreaList.fromJson(Map<String, dynamic> json) => AreaList(
        id: DataParser.toInt(json["id"]),
        name: json["name"]?.toString(),
        districtId: json["district_id"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "district_id": districtId,
      };
}

// To parse this JSON data, do
//
//     final districtsModel = districtsModelFromJson(jsonString);

import 'dart:convert';
import 'package:percelo_merchant/GlobalUtils/data_parser.dart';

DistrictsModel districtsModelFromJson(String str) =>
    DistrictsModel.fromJson(json.decode(str));

String districtsModelToJson(DistrictsModel data) => json.encode(data.toJson());

class DistrictsModel {
  DistrictsModel({
    this.success,
    this.districtList,
  });

  bool? success;
  List<DistrictList>? districtList;

  factory DistrictsModel.fromJson(Map<String, dynamic> json) => DistrictsModel(
        success: DataParser.toBool(json["success"]),
        districtList: json["district_list"] == null
            ? null
            : List<DistrictList>.from(
                json["district_list"].map((x) => DistrictList.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "district_list": districtList == null
            ? null
            : List<dynamic>.from(districtList!.map((x) => x.toJson())),
      };
}

class DistrictList {
  DistrictList({
    this.id,
    this.name,
    this.divisionId,
  });

  int? id;
  String? name;
  dynamic divisionId;

  factory DistrictList.fromJson(Map<String, dynamic> json) => DistrictList(
        id: DataParser.toInt(json["id"]),
        name: json["name"]?.toString(),
        divisionId: json["division_id"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "division_id": divisionId,
      };
}

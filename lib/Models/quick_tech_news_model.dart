import 'package:percelo_merchant/GlobalUtils/data_parser.dart';

class QuickTechNewsModel {
  QuickTechNewsModel({
      this.success, 
      this.notices,});

  QuickTechNewsModel.fromJson(dynamic json) {
    if (json is Map) {
      success = DataParser.toBool(json['success']);
      if (json['notices'] != null) {
        notices = [];
        json['notices'].forEach((v) {
          notices?.add(Notices.fromJson(v));
        });
      }
    }
  }
  bool? success;
  List<Notices>? notices;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = success;
    if (notices != null) {
      map['notices'] = notices?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

class Notices {
  Notices({
      this.id, 
      this.title, 
      this.slug, 
      this.text, 
      this.status, 
      this.createdAt, 
      this.updatedAt,});

  Notices.fromJson(dynamic json) {
    if (json is Map) {
      id = DataParser.toInt(json['id']);
      title = DataParser.toStringValue(json['title']);
      slug = DataParser.toStringValue(json['slug']);
      text = DataParser.toStringValue(json['text']);
      status = DataParser.toStringValue(json['status']);
      createdAt = DataParser.toStringValue(json['created_at']);
      updatedAt = DataParser.toStringValue(json['updated_at']);
    }
  }
  int? id;
  String? title;
  String? slug;
  String? text;
  String? status;
  String? createdAt;
  String? updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['title'] = title;
    map['slug'] = slug;
    map['text'] = text;
    map['status'] = status;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    return map;
  }

}

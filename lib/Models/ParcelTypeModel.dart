import 'package:percelo_merchant/GlobalUtils/data_parser.dart';

class ParcelTypeModel {
  int id;
  String title;
  String slug;
  String createdAt;
  String updatedAt;

  ParcelTypeModel({
    required this.id,
    required this.title,
    required this.slug,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ParcelTypeModel.fromJson(Map<String, dynamic> json) {
    return ParcelTypeModel(
      id: DataParser.toInt(json['id']) ?? 0,
      title: DataParser.toStringValue(json['title']) ?? '',
      slug: DataParser.toStringValue(json['slug']) ?? '',
      createdAt: DataParser.toStringValue(json['created_at']) ?? '',
      updatedAt: DataParser.toStringValue(json['updated_at']) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'slug': slug,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

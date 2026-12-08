import 'package:percelo_merchant/GlobalUtils/data_parser.dart';

class QuickTechNotificationModel {
  QuickTechNotificationModel({
      this.success, 
      this.totalCount, 
      this.notifications,});

  QuickTechNotificationModel.fromJson(dynamic json) {
    if (json is Map) {
      success = DataParser.toBool(json['success']);
      totalCount = DataParser.toInt(json['total_count']);
      if (json['notifications'] != null) {
        notifications = [];
        json['notifications'].forEach((v) {
          notifications?.add(Notifications.fromJson(v));
        });
      }
    }
  }
  bool? success;
  int? totalCount;
  List<Notifications>? notifications;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = success;
    map['total_count'] = totalCount;
    if (notifications != null) {
      map['notifications'] = notifications?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

class Notifications {
  Notifications({
      this.id, 
      this.title, 
      this.description, 
      this.merchantId, 
      this.isRead, 
      this.percelStatus, 
      this.status, 
      this.createdAt, 
      this.updatedAt,});

  Notifications.fromJson(dynamic json) {
    if (json is Map) {
      id = DataParser.toInt(json['id']);
      title = DataParser.toStringValue(json['title']);
      description = DataParser.toStringValue(json['description']);
      merchantId = DataParser.toStringValue(json['merchantId']);
      isRead = DataParser.toStringValue(json['is_read']);
      percelStatus = DataParser.toStringValue(json['percel_status']);
      status = DataParser.toStringValue(json['status']);
      createdAt = DataParser.toStringValue(json['created_at']);
      updatedAt = DataParser.toStringValue(json['updated_at']);
    }
  }
  int? id;
  String? title;
  String? description;
  String? merchantId;
  String? isRead;
  String? percelStatus;
  String? status;
  String? createdAt;
  String? updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['title'] = title;
    map['description'] = description;
    map['merchantId'] = merchantId;
    map['is_read'] = isRead;
    map['percel_status'] = percelStatus;
    map['status'] = status;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    return map;
  }

}

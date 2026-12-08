import 'package:percelo_merchant/GlobalUtils/data_parser.dart';

class PaymentModel {
  int? _id;
  int? _merchantId;
  int? _parcelId;
  String? _createdAt;
  String? _updatedAt;

  PaymentModel({
    int? id,
    int? merchantId,
    int? parcelId,
    String? createdAt,
    String? updatedAt,
  }) {
    _id = id;
    _merchantId = merchantId;
    _parcelId = parcelId;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
  }

  int? get id => _id;
  set id(int? id) => _id = id;
  int? get merchantId => _merchantId;
  set merchantId(int? merchantId) => _merchantId = merchantId;
  int? get parcelId => _parcelId;
  set parcelId(int? parcelId) => _parcelId = parcelId;
  String? get createdAt => _createdAt;
  set createdAt(String? createdAt) => _createdAt = createdAt;
  String? get updatedAt => _updatedAt;
  set updatedAt(String? updatedAt) => _updatedAt = updatedAt;

  PaymentModel.fromJson(Map<String, dynamic> json) {
    _id = DataParser.toInt(json['id']);
    _merchantId = DataParser.toInt(json['merchantId']);
    _parcelId = DataParser.toInt(json['parcelId']);
    _createdAt = DataParser.toStringValue(json['created_at']);
    _updatedAt = DataParser.toStringValue(json['updated_at']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = _id;
    data['merchantId'] = _merchantId;
    data['parcelId'] = _parcelId;
    data['created_at'] = _createdAt;
    data['updated_at'] = _updatedAt;
    return data;
  }
}

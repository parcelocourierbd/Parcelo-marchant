import 'package:percelo_merchant/GlobalUtils/data_parser.dart';

class CodChargeModel {
  dynamic _id;
  dynamic _codcharge;
  dynamic _status;
  dynamic _createdAt;
  dynamic _updatedAt;

  CodChargeModel({
    dynamic id,
    dynamic codcharge,
    dynamic status,
    dynamic createdAt,
    dynamic updatedAt,
  }) {
    _id = id;
    _codcharge = codcharge;
    _status = status;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
  }

  dynamic get id => _id;
  set id(dynamic id) => _id = id;
  dynamic get codcharge => _codcharge;
  set codcharge(dynamic codcharge) => _codcharge = codcharge;
  dynamic get status => _status;
  set status(dynamic status) => _status = status;
  dynamic get createdAt => _createdAt;
  set createdAt(dynamic createdAt) => _createdAt = createdAt;
  dynamic get updatedAt => _updatedAt;
  set updatedAt(dynamic updatedAt) => _updatedAt = updatedAt;

  CodChargeModel.fromJson(Map<dynamic, dynamic> json) {
    _id = DataParser.toInt(json['id']) ?? DataParser.toStringValue(json['id']);
    _codcharge = DataParser.toDouble(json['codcharge']) ?? DataParser.toStringValue(json['codcharge']);
    _status = DataParser.toInt(json['status']) ?? DataParser.toStringValue(json['status']);
    _createdAt = DataParser.toStringValue(json['created_at']);
    _updatedAt = DataParser.toStringValue(json['updated_at']);
  }

  Map<dynamic, dynamic> toJson() {
    final Map<dynamic, dynamic> data = Map<dynamic, dynamic>();
    data['id'] = _id;
    data['codcharge'] = _codcharge;
    data['status'] = _status;
    data['created_at'] = _createdAt;
    data['updated_at'] = _updatedAt;
    return data;
  }
}

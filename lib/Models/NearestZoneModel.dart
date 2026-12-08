import 'package:percelo_merchant/GlobalUtils/data_parser.dart';

class NearestZoneModel {
  dynamic _id;
  dynamic _zonename;
  dynamic _status;
  dynamic _createdAt;
  dynamic _updatedAt;

  NearestZoneModel(
      {dynamic id,
      dynamic zonename,
      dynamic status,
      dynamic createdAt,
      dynamic updatedAt}) {
    _id = id;
    _zonename = zonename;
    _status = status;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
  }

  dynamic get id => _id;
  set id(dynamic id) => _id = id;
  dynamic get zonename => _zonename;
  set zonename(dynamic zonename) => _zonename = zonename;
  dynamic get status => _status;
  set status(dynamic status) => _status = status;
  dynamic get createdAt => _createdAt;
  set createdAt(dynamic createdAt) => _createdAt = createdAt;
  dynamic get updatedAt => _updatedAt;
  set updatedAt(dynamic updatedAt) => _updatedAt = updatedAt;

  NearestZoneModel.fromJson(Map<dynamic, dynamic> json) {
    _id = DataParser.toInt(json['id']) ?? DataParser.toStringValue(json['id']);
    _zonename = DataParser.toStringValue(json['zonename']);
    _status = DataParser.toInt(json['status']) ?? DataParser.toStringValue(json['status']);
    _createdAt = DataParser.toStringValue(json['created_at']);
    _updatedAt = DataParser.toStringValue(json['updated_at']);
  }

  Map<dynamic, dynamic> toJson() {
    final Map<dynamic, dynamic> data = Map<dynamic, dynamic>();
    data['id'] = _id;
    data['zonename'] = _zonename;
    data['status'] = _status;
    data['created_at'] = _createdAt;
    data['updated_at'] = _updatedAt;
    return data;
  }
}

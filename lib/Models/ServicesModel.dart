import 'package:percelo_merchant/GlobalUtils/data_parser.dart';

class ServicesModel {
  dynamic _id;
  dynamic _title;
  dynamic _slug;
  dynamic _subtitle;
  dynamic _time;
  dynamic _deliverycharge;
  dynamic _extradeliverycharge;
  dynamic _description;
  dynamic _status;
  dynamic _createdAt;
  dynamic _updatedAt;
  dynamic _cod;

  ServicesModel({
    dynamic id,
    dynamic title,
    dynamic slug,
    dynamic subtitle,
    dynamic time,
    dynamic deliverycharge,
    dynamic extradeliverycharge,
    dynamic description,
    dynamic status,
    dynamic createdAt,
    dynamic updatedAt,
    dynamic cod,
  }) {
    _id = id;
    _title = title;
    _slug = slug;
    _subtitle = subtitle;
    _time = time;
    _deliverycharge = deliverycharge;
    _extradeliverycharge = extradeliverycharge;
    _description = description;
    _status = status;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _cod = cod;
  }

  dynamic get id => _id;
  set id(dynamic id) => _id = id;
  dynamic get title => _title;
  set title(dynamic title) => _title = title;
  dynamic get slug => _slug;
  set slug(dynamic slug) => _slug = slug;
  dynamic get subtitle => _subtitle;
  set subtitle(dynamic subtitle) => _subtitle = subtitle;
  dynamic get time => _time;
  set time(dynamic time) => _time = time;
  dynamic get deliverycharge => _deliverycharge;
  set deliverycharge(dynamic deliverycharge) =>
      _deliverycharge = deliverycharge;
  dynamic get extradeliverycharge => _extradeliverycharge;
  set extradeliverycharge(dynamic extradeliverycharge) =>
      _extradeliverycharge = extradeliverycharge;
  dynamic get description => _description;
  set description(dynamic description) => _description = description;
  dynamic get status => _status;
  set status(dynamic status) => _status = status;
  dynamic get createdAt => _createdAt;
  set createdAt(dynamic createdAt) => _createdAt = createdAt;
  dynamic get updatedAt => _updatedAt;
  set updatedAt(dynamic updatedAt) => _updatedAt = updatedAt;
  dynamic get cod => _cod;
  set cod(dynamic cod) => _cod = cod;

  ServicesModel.fromJson(Map<dynamic, dynamic> json) {
    _id = DataParser.toInt(json['id']) ?? DataParser.toStringValue(json['id']);
    _title = DataParser.toStringValue(json['title']);
    _slug = DataParser.toStringValue(json['slug']);
    _subtitle = DataParser.toStringValue(json['subtitle']);
    _time = DataParser.toStringValue(json['time']);
    _deliverycharge = DataParser.toStringValue(json['deliverycharge']);
    _extradeliverycharge = DataParser.toStringValue(json['extradeliverycharge']);
    _description = DataParser.toStringValue(json['description']);
    _status = DataParser.toInt(json['status']) ?? DataParser.toStringValue(json['status']);
    _createdAt = DataParser.toStringValue(json['created_at']);
    _updatedAt = DataParser.toStringValue(json['updated_at']);
    _cod = DataParser.toStringValue(json['cod']);
  }

  Map<dynamic, dynamic> toJson() {
    final Map<dynamic, dynamic> data = Map<dynamic, dynamic>();
    data['id'] = _id;
    data['title'] = _title;
    data['slug'] = _slug;
    data['subtitle'] = _subtitle;
    data['time'] = _time;
    data['deliverycharge'] = _deliverycharge;
    data['extradeliverycharge'] = _extradeliverycharge;
    data['description'] = _description;
    data['status'] = _status;
    data['created_at'] = _createdAt;
    data['updated_at'] = _updatedAt;
    return data;
  }
}

import 'package:percelo_merchant/GlobalUtils/data_parser.dart';

class QuickTechCustomerInfoModel {
  QuickTechCustomerInfoModel({
      this.success, 
      this.delivered, 
      this.returned,});

  QuickTechCustomerInfoModel.fromJson(dynamic json) {
    if (json is Map) {
      success = DataParser.toBool(json['success']);
      delivered = DataParser.toInt(json['delivered']);
      returned = DataParser.toInt(json['returned']);
    }
  }
  bool? success;
  int? delivered;
  int? returned;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = success;
    map['delivered'] = delivered;
    map['returned'] = returned;
    return map;
  }

}

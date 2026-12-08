import 'package:percelo_merchant/GlobalUtils/data_parser.dart';
import 'MerchantModel.dart';

class MerchantAuthModel {
  bool? success;
  String? message;
  MerchantModel? data;
  bool? wrongPassword;
  bool? verified;

  MerchantAuthModel({
    this.success,
    this.message,
    this.data,
    this.wrongPassword,
    this.verified,
  });

  factory MerchantAuthModel.fromJson(Map<String, dynamic> json) {
    return MerchantAuthModel(
      success: DataParser.toBool(json['success']),
      message: DataParser.toStringValue(json['message']),
      data: json['data'] != null ? MerchantModel.fromJson(json['data']) : null,
      wrongPassword: DataParser.toBool(json['wrongPassword']),
      verified: DataParser.toBool(json['verified']),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {};
    map['success'] = success;
    map['message'] = message;
    if (data != null) {
      map['data'] = data!.toJson();
    }
    map['wrongPassword'] = wrongPassword;
    map['verified'] = verified;
    return map;
  }
}

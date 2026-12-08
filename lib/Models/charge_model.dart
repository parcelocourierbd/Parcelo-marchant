import 'package:percelo_merchant/GlobalUtils/data_parser.dart';

class ChargeCalculateModel {
  ChargeCalculateModel({
    this.deliveryCharge,
    this.codCharge,
  });

  final num? deliveryCharge;
  final num? codCharge;

  factory ChargeCalculateModel.fromJson(Map<String, dynamic> json) {
    return ChargeCalculateModel(
      deliveryCharge: DataParser.toDouble(json["delivery_charge"]),
      codCharge: DataParser.toDouble(json["cod_charge"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "delivery_charge": deliveryCharge,
        "cod_charge": codCharge,
      };
}

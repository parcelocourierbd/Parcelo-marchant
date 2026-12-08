import 'package:percelo_merchant/GlobalUtils/data_parser.dart';

class PickupModel {
  final String? id;
  final String? pickuptype;
  final String? date;
  final String? pickupAddress;
  final String? merchantId;
  final dynamic note;
  final dynamic estimedparcel;
  final String? area;
  final dynamic agent;
  final dynamic deliveryman;
  final String? status;
  final String? createdAt;
  final String? updatedAt;

  PickupModel({
    this.id,
    this.pickuptype,
    this.date,
    this.pickupAddress,
    this.merchantId,
    this.note,
    this.estimedparcel,
    this.area,
    this.agent,
    this.deliveryman,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  PickupModel.fromJson(Map<String, dynamic> json)
    : id = DataParser.toStringValue(json['id']),
      pickuptype = DataParser.toStringValue(json['pickuptype']),
      date = DataParser.toStringValue(json['date']),
      pickupAddress = DataParser.toStringValue(json['pickupAddress']),
      merchantId = DataParser.toStringValue(json['merchantId']),
      note = DataParser.toStringValue(json['note']) ?? json['note'],
      estimedparcel = DataParser.toStringValue(json['estimedparcel']) ?? json['estimedparcel'],
      area = DataParser.toStringValue(json['area']),
      agent = json['agent'],
      deliveryman = json['deliveryman'],
      status = DataParser.toStringValue(json['status']),
      createdAt = DataParser.toStringValue(json['created_at']),
      updatedAt = DataParser.toStringValue(json['updated_at']);

  Map<String, dynamic> toJson() => {
    'id' : id,
    'pickuptype' : pickuptype,
    'date' : date,
    'pickupAddress' : pickupAddress,
    'merchantId' : merchantId,
    'note' : note,
    'estimedparcel' : estimedparcel,
    'area' : area,
    'agent' : agent,
    'deliveryman' : deliveryman,
    'status' : status,
    'created_at' : createdAt,
    'updated_at' : updatedAt
  };
}

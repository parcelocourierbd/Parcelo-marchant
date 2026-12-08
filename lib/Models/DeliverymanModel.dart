import 'package:percelo_merchant/GlobalUtils/data_parser.dart';

class DeliverymanModel {
  int? id;
  int? area;
  String? name;
  String? email;
  String? phone;
  String? designation;
  String? password;
  String? passwordReset;
  String? image;
  int? status;
  String? createdAt;
  String? updatedAt;

  DeliverymanModel({
    this.id,
    this.area,
    this.name,
    this.email,
    this.phone,
    this.designation,
    this.password,
    this.passwordReset,
    this.image,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory DeliverymanModel.fromJson(Map<String, dynamic> json) {
    return DeliverymanModel(
      id: DataParser.toInt(json['id']),
      area: DataParser.toInt(json['area']),
      name: DataParser.toStringValue(json['name']),
      email: DataParser.toStringValue(json['email']),
      phone: DataParser.toStringValue(json['phone']),
      designation: DataParser.toStringValue(json['designation']),
      password: DataParser.toStringValue(json['password']),
      passwordReset: DataParser.toStringValue(json['passwordReset']),
      image: DataParser.toStringValue(json['image']),
      status: DataParser.toInt(json['status']),
      createdAt: DataParser.toStringValue(json['created_at']),
      updatedAt: DataParser.toStringValue(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'area': area,
      'name': name,
      'email': email,
      'phone': phone,
      'designation': designation,
      'password': password,
      'passwordReset': passwordReset,
      'image': image,
      'status': status,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

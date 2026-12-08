// To parse this JSON data, do
//
//     final trackModel = trackModelFromJson(jsondynamic);

import 'dart:convert';

TrackModel trackModelFromJson(dynamic str) =>
    TrackModel.fromJson(json.decode(str));

dynamic trackModelToJson(TrackModel data) => json.encode(data.toJson());

class TrackModel {
  bool? success;
  String? message;
  Parcel? parcel;
  List<TrackInfo>? trackInfos;

  TrackModel({
    this.success,
    this.message,
    this.parcel,
    this.trackInfos,
  });

  factory TrackModel.fromJson(Map<String, dynamic> json) => TrackModel(
    success: json["success"] ?? false,
    message: json["message"]?.toString(),
    parcel: json["parcel"] != null ? Parcel.fromJson(json["parcel"]) : null,
    trackInfos: json["trackInfos"] != null
        ? List<TrackInfo>.from(
        json["trackInfos"].map((x) => TrackInfo.fromJson(x)))
        : [],
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "parcel": parcel?.toJson(),
    "trackInfos": trackInfos?.map((x) => x.toJson()).toList(),
  };
}

class Parcel {
  String? firstName;
  String? lastName;
  String? phoneNumber;
  String? emailAddress;
  String? companyName;
  String? mstatus;
  String? mid;
  String? id;
  String? areaId;
  String? divisionId;
  String? upDistrictId;
  String? reciveZone;
  String? invoiceNo;
  String? merchantId;
  String? paymentInvoice;
  String? cod;
  String? merchantAmount;
  String? merchantDue;
  String? merchantpayStatus;
  String? merchantPaid;
  String? recipientName;
  String? recipientAddress;
  String? recipientPhone;
  String? note;
  String? deliveryCharge;
  String? codCharge;
  String? productPrice;
  String? deliverymanId;
  String? deliverymanAmount;
  String? dPayinvoice;
  String? deliverymanPaystatus;
  String? pickupmanId;
  String? agentId;
  String? courierId;
  String? courierMetadata;
  String? agentAmount;
  String? aPayinvoice;
  String? agentPaystatus;
  String? productWeight;
  String? trackingCode;
  String? percelType;
  String? helpNumber;
  String? orderType;
  String? secondaryPhone;
  String? codType;
  String? salePrice;
  String? invoiceId;
  String? verifyToken;
  String? verifyStatus;
  String? status;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? deliverymanName;
  String? deliverymanPhone;
  String? pickupmanName;
  String? pickupmanPhone;

  Parcel({
    this.firstName,
    this.lastName,
    this.phoneNumber,
    this.emailAddress,
    this.companyName,
    this.mstatus,
    this.mid,
    this.id,
    this.areaId,
    this.divisionId,
    this.upDistrictId,
    this.reciveZone,
    this.invoiceNo,
    this.merchantId,
    this.paymentInvoice,
    this.cod,
    this.merchantAmount,
    this.merchantDue,
    this.merchantpayStatus,
    this.merchantPaid,
    this.recipientName,
    this.recipientAddress,
    this.recipientPhone,
    this.note,
    this.deliveryCharge,
    this.codCharge,
    this.productPrice,
    this.deliverymanId,
    this.deliverymanAmount,
    this.dPayinvoice,
    this.deliverymanPaystatus,
    this.pickupmanId,
    this.agentId,
    this.courierId,
    this.courierMetadata,
    this.agentAmount,
    this.aPayinvoice,
    this.agentPaystatus,
    this.productWeight,
    this.trackingCode,
    this.percelType,
    this.helpNumber,
    this.orderType,
    this.secondaryPhone,
    this.codType,
    this.salePrice,
    this.invoiceId,
    this.verifyToken,
    this.verifyStatus,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.deliverymanName,
    this.deliverymanPhone,
    this.pickupmanName,
    this.pickupmanPhone,
  });

  factory Parcel.fromJson(Map<String, dynamic> json) => Parcel(
    firstName: json["firstName"]?.toString(),
    lastName: json["lastName"]?.toString(),
    phoneNumber: json["phoneNumber"]?.toString(),
    emailAddress: json["emailAddress"]?.toString(),
    companyName: json["companyName"]?.toString(),
    mstatus: json["mstatus"]?.toString(),
    mid: json["mid"]?.toString(),
    id: json["id"]?.toString(),
    areaId: json["area_id"]?.toString(),
    divisionId: json["division_id"]?.toString(),
    upDistrictId: json["up_district_id"]?.toString(),
    reciveZone: json["reciveZone"]?.toString(),
    invoiceNo: json["invoiceNo"]?.toString(),
    merchantId: json["merchantId"]?.toString(),
    paymentInvoice: json["paymentInvoice"]?.toString(),
    cod: json["cod"]?.toString(),
    merchantAmount: json["merchantAmount"]?.toString(),
    merchantDue: json["merchantDue"]?.toString(),
    merchantpayStatus: json["merchantpayStatus"]?.toString(),
    merchantPaid: json["merchantPaid"]?.toString(),
    recipientName: json["recipientName"]?.toString(),
    recipientAddress: json["recipientAddress"]?.toString(),
    recipientPhone: json["recipientPhone"]?.toString(),
    note: json["note"]?.toString(),
    deliveryCharge: json["deliveryCharge"]?.toString(),
    codCharge: json["codCharge"]?.toString(),
    productPrice: json["productPrice"]?.toString(),
    deliverymanId: json["deliverymanId"]?.toString(),
    deliverymanAmount: json["deliverymanAmount"]?.toString(),
    dPayinvoice: json["dPayinvoice"]?.toString(),
    deliverymanPaystatus: json["deliverymanPaystatus"]?.toString(),
    pickupmanId: json["pickupmanId"]?.toString(),
    agentId: json["agentId"]?.toString(),
    courierId: json["courierId"]?.toString(),
    courierMetadata: json["courierMetadata"]?.toString(),
    agentAmount: json["agentAmount"]?.toString(),
    aPayinvoice: json["aPayinvoice"]?.toString(),
    agentPaystatus: json["agentPaystatus"]?.toString(),
    productWeight: json["productWeight"]?.toString(),
    trackingCode: json["trackingCode"]?.toString(),
    percelType: json["percelType"]?.toString(),
    helpNumber: json["helpNumber"]?.toString(),
    orderType: json["orderType"]?.toString(),
    secondaryPhone: json["secondaryPhone"]?.toString(),
    codType: json["codType"]?.toString(),
    salePrice: json["sale_price"]?.toString(),
    invoiceId: json["invoice_id"]?.toString(),
    verifyToken: json["verifyToken"]?.toString(),
    verifyStatus: json["verifyStatus"]?.toString(),
    status: json["status"]?.toString(),
    createdAt: json["created_at"] != null ? DateTime.parse(json["created_at"]) : null,
    updatedAt: json["updated_at"] != null ? DateTime.parse(json["updated_at"]) : null,
    deliverymanName: json["deliveryman_name"]?.toString(),
    deliverymanPhone: json["deliveryman_phone"]?.toString(),
    pickupmanName: json["pickupman_name"]?.toString(),
    pickupmanPhone: json["pickupman_phone"]?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "firstName": firstName,
    "lastName": lastName,
    "phoneNumber": phoneNumber,
    "emailAddress": emailAddress,
    "companyName": companyName,
    "mstatus": mstatus,
    "mid": mid,
    "id": id,
    "area_id": areaId,
    "division_id": divisionId,
    "up_district_id": upDistrictId,
    "reciveZone": reciveZone,
    "invoiceNo": invoiceNo,
    "merchantId": merchantId,
    "paymentInvoice": paymentInvoice,
    "cod": cod,
    "merchantAmount": merchantAmount,
    "merchantDue": merchantDue,
    "merchantpayStatus": merchantpayStatus,
    "merchantPaid": merchantPaid,
    "recipientName": recipientName,
    "recipientAddress": recipientAddress,
    "recipientPhone": recipientPhone,
    "note": note,
    "deliveryCharge": deliveryCharge,
    "codCharge": codCharge,
    "productPrice": productPrice,
    "deliverymanId": deliverymanId,
    "deliverymanAmount": deliverymanAmount,
    "dPayinvoice": dPayinvoice,
    "deliverymanPaystatus": deliverymanPaystatus,
    "pickupmanId": pickupmanId,
    "agentId": agentId,
    "courierId": courierId,
    "courierMetadata": courierMetadata,
    "agentAmount": agentAmount,
    "aPayinvoice": aPayinvoice,
    "agentPaystatus": agentPaystatus,
    "productWeight": productWeight,
    "trackingCode": trackingCode,
    "percelType": percelType,
    "helpNumber": helpNumber,
    "orderType": orderType,
    "secondaryPhone": secondaryPhone,
    "codType": codType,
    "sale_price": salePrice,
    "invoice_id": invoiceId,
    "verifyToken": verifyToken,
    "verifyStatus": verifyStatus,
    "status": status,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "deliveryman_name": deliverymanName,
    "deliveryman_phone": deliverymanPhone,
    "pickupman_name": pickupmanName,
    "pickupman_phone": pickupmanPhone,
  };
}

class TrackInfo {
  String? id;
  String? parcelId;
  String? note;
  DateTime? createdAt;
  DateTime? updatedAt;

  TrackInfo({
    this.id,
    this.parcelId,
    this.note,
    this.createdAt,
    this.updatedAt,
  });

  factory TrackInfo.fromJson(Map<String, dynamic> json) => TrackInfo(
    id: json["id"]?.toString(),
    parcelId: json["parcelId"]?.toString(),
    note: json["note"]?.toString(),
    createdAt: json["created_at"] != null ? DateTime.parse(json["created_at"]) : null,
    updatedAt: json["updated_at"] != null ? DateTime.parse(json["updated_at"]) : null,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "parcelId": parcelId,
    "note": note,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}

import 'package:percelo_merchant/GlobalUtils/data_parser.dart';

class ParcelTrackModel {
  bool? success;
  String? message;
  Data? data;

  ParcelTrackModel({this.success, this.message, this.data});

  factory ParcelTrackModel.fromJson(Map<String, dynamic> json) {
    return ParcelTrackModel(
      success: DataParser.toBool(json['success']),
      message: DataParser.toStringValue(json['message']),
      data: json['parcel'] != null
          ? Data.fromJson(json['parcel'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    'parcel': data?.toJson(),
  };
}

class Data {
  dynamic id;
  dynamic invoiceNo;
  dynamic merchantId;
  dynamic paymentInvoice;
  dynamic cod;
  dynamic merchantAmount;
  dynamic merchantDue;
  dynamic merchantpayStatus;
  dynamic merchantPaid;
  dynamic recipientName;
  dynamic recipientAddress;
  dynamic recipientPhone;
  dynamic secondaryPhone;
  dynamic note;
  dynamic deliveryCharge;
  dynamic codCharge;
  dynamic productPrice;
  dynamic deliverymanId;
  dynamic deliverymanAmount;
  dynamic dPayinvoice;
  dynamic deliverymanPaystatus;
  dynamic pickupmanId;
  dynamic agentId;
  dynamic agentAmount;
  dynamic aPayinvoice;
  dynamic agentPaystatus;
  dynamic productWeight;
  dynamic trackingCode;
  dynamic percelType;
  dynamic helpNumber;
  dynamic reciveZone;
  dynamic orderType;
  dynamic codType;
  dynamic salePrice;
  dynamic invoiceId;
  dynamic verifyToken;
  dynamic verifyStatus;
  dynamic status;
  dynamic createdAt;
  dynamic updatedAt;
  dynamic firstName;
  dynamic lastName;
  dynamic phoneNumber;
  dynamic emailAddress;
  dynamic companyName;
  dynamic mstatus;
  dynamic mid;

  Data({
    this.id,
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
    this.secondaryPhone,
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
    this.agentAmount,
    this.aPayinvoice,
    this.agentPaystatus,
    this.productWeight,
    this.trackingCode,
    this.percelType,
    this.helpNumber,
    this.reciveZone,
    this.orderType,
    this.codType,
    this.salePrice,
    this.invoiceId,
    this.verifyToken,
    this.verifyStatus,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.firstName,
    this.lastName,
    this.phoneNumber,
    this.emailAddress,
    this.companyName,
    this.mstatus,
    this.mid,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: DataParser.toInt(json['id']) ?? DataParser.toStringValue(json['id']),
      invoiceNo: DataParser.toStringValue(json['invoiceNo']),
      merchantId: DataParser.toStringValue(json['merchantId']),
      paymentInvoice: DataParser.toStringValue(json['paymentInvoice']),
      cod: DataParser.toStringValue(json['cod']),
      merchantAmount: DataParser.toStringValue(json['merchantAmount']),
      merchantDue: DataParser.toStringValue(json['merchantDue']),
      merchantpayStatus: DataParser.toStringValue(json['merchantpayStatus']),
      merchantPaid: DataParser.toStringValue(json['merchantPaid']),
      recipientName: DataParser.toStringValue(json['recipientName']),
      recipientAddress: DataParser.toStringValue(json['recipientAddress']),
      recipientPhone: DataParser.toStringValue(json['recipientPhone']),
      secondaryPhone: DataParser.toStringValue(json['secondaryPhone']),
      note: DataParser.toStringValue(json['note']),
      deliveryCharge: DataParser.toStringValue(json['deliveryCharge']),
      codCharge: DataParser.toStringValue(json['codCharge']),
      productPrice: DataParser.toStringValue(json['productPrice']),
      deliverymanId: DataParser.toStringValue(json['deliverymanId']),
      deliverymanAmount: DataParser.toStringValue(json['deliverymanAmount']),
      dPayinvoice: DataParser.toStringValue(json['dPayinvoice']),
      deliverymanPaystatus: DataParser.toStringValue(json['deliverymanPaystatus']),
      pickupmanId: DataParser.toStringValue(json['pickupmanId']),
      agentId: DataParser.toStringValue(json['agentId']),
      agentAmount: DataParser.toStringValue(json['agentAmount']),
      aPayinvoice: DataParser.toStringValue(json['aPayinvoice']),
      agentPaystatus: DataParser.toStringValue(json['agentPaystatus']),
      productWeight: DataParser.toStringValue(json['productWeight']),
      trackingCode: DataParser.toStringValue(json['trackingCode']),
      percelType: DataParser.toStringValue(json['percelType']),
      helpNumber: DataParser.toStringValue(json['helpNumber']),
      reciveZone: DataParser.toStringValue(json['reciveZone']),
      orderType: DataParser.toStringValue(json['orderType']),
      codType: DataParser.toStringValue(json['codType']),
      salePrice: DataParser.toStringValue(json['sale_price']),
      invoiceId: DataParser.toStringValue(json['invoice_id']),
      verifyToken: DataParser.toStringValue(json['verifyToken']),
      verifyStatus: DataParser.toStringValue(json['verifyStatus']),
      status: DataParser.toStringValue(json['status']),
      createdAt: DataParser.toStringValue(json['created_at']),
      updatedAt: DataParser.toStringValue(json['updated_at']),
      firstName: DataParser.toStringValue(json['firstName']),
      lastName: DataParser.toStringValue(json['lastName']),
      phoneNumber: DataParser.toStringValue(json['phoneNumber']),
      emailAddress: DataParser.toStringValue(json['emailAddress']),
      companyName: DataParser.toStringValue(json['companyName']),
      mstatus: DataParser.toStringValue(json['mstatus']),
      mid: DataParser.toStringValue(json['mid']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'invoiceNo': invoiceNo,
    'merchantId': merchantId,
    'paymentInvoice': paymentInvoice,
    'cod': cod,
    'merchantAmount': merchantAmount,
    'merchantDue': merchantDue,
    'merchantpayStatus': merchantpayStatus,
    'merchantPaid': merchantPaid,
    'recipientName': recipientName,
    'recipientAddress': recipientAddress,
    'recipientPhone': recipientPhone,
    'secondaryPhone': secondaryPhone,
    'note': note,
    'deliveryCharge': deliveryCharge,
    'codCharge': codCharge,
    'productPrice': productPrice,
    'deliverymanId': deliverymanId,
    'deliverymanAmount': deliverymanAmount,
    'dPayinvoice': dPayinvoice,
    'deliverymanPaystatus': deliverymanPaystatus,
    'pickupmanId': pickupmanId,
    'agentId': agentId,
    'agentAmount': agentAmount,
    'aPayinvoice': aPayinvoice,
    'agentPaystatus': agentPaystatus,
    'productWeight': productWeight,
    'trackingCode': trackingCode,
    'percelType': percelType,
    'helpNumber': helpNumber,
    'reciveZone': reciveZone,
    'orderType': orderType,
    'codType': codType,
    'sale_price': salePrice,
    'invoice_id': invoiceId,
    'verifyToken': verifyToken,
    'verifyStatus': verifyStatus,
    'status': status,
    'created_at': createdAt,
    'updated_at': updatedAt,
    'firstName': firstName,
    'lastName': lastName,
    'phoneNumber': phoneNumber,
    'emailAddress': emailAddress,
    'companyName': companyName,
    'mstatus': mstatus,
    'mid': mid,
  };
}

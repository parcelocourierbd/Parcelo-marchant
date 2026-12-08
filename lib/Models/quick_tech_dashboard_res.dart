import 'package:percelo_merchant/GlobalUtils/data_parser.dart';
import 'package:percelo_merchant/Merchant/Parcel/models/districts_model.dart';
import 'package:percelo_merchant/Merchant/Parcel/models/get_area_model.dart';

import 'ParcelModel.dart';

class QuickTechDashboardRes {
  int? id;
  String? areaId;
  String? divisionId;
  String? upDistrictId;
  dynamic reciveZone;
  dynamic invoiceNo;
  String? merchantId;
  dynamic paymentInvoice;
  String? cod;
  String? merchantAmount;
  String? merchantDue;
  dynamic merchantpayStatus;
  String? merchantPaid;
  String? recipientName;
  String? recipientAddress;
  String? recipientPhone;
  dynamic senderName;
  dynamic senderPhone;
  String? note;
  String? deliveryCharge;
  String? deliveryArea;
  dynamic codCharge;
  dynamic productPrice;
  dynamic deliverymanId;
  dynamic deliverymanAmount;
  dynamic dPayinvoice;
  dynamic dCommisionPayStatus;
  dynamic deliverymanPaystatus;
  dynamic pickupmanId;
  dynamic pickupagentId;
  dynamic pickupagentAmount;
  dynamic pickupagentPaystatus;
  dynamic pickupaPayinvoice;
  dynamic agentId;
  dynamic courierId;
  dynamic courierMetadata;
  dynamic agentAmount;
  dynamic aPayinvoice;
  dynamic agentPaystatus;
  dynamic cancelledHandover;
  dynamic cancelledAgent;
  dynamic cancelledReport;
  String? productWeight;
  String? trackingCode;
  String? percelType;
  String? isExchange;
  dynamic reschedule;
  dynamic helpNumber;
  String? orderType;
  dynamic secondaryPhone;
  String? codType;
  dynamic salePrice;
  dynamic invoiceId;
  dynamic verifyToken;
  String? verifyStatus;
  dynamic editLimit;
  String? status;
  dynamic orderlevel;
  String? createdAt;
  String? updatedAt;
  String? deliveryItem;
  String? deliveryService;
  Merchant? merchant;
  dynamic division;
  DistrictsModel? district;
  AreaList? area;
  dynamic union;
  List<dynamic>? supports;

  QuickTechDashboardRes({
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
    this.senderName,
    this.senderPhone,
    this.note,
    this.deliveryCharge,
    this.deliveryArea,
    this.codCharge,
    this.productPrice,
    this.deliverymanId,
    this.deliverymanAmount,
    this.dPayinvoice,
    this.dCommisionPayStatus,
    this.deliverymanPaystatus,
    this.pickupmanId,
    this.pickupagentId,
    this.pickupagentAmount,
    this.pickupagentPaystatus,
    this.pickupaPayinvoice,
    this.agentId,
    this.courierId,
    this.courierMetadata,
    this.agentAmount,
    this.aPayinvoice,
    this.agentPaystatus,
    this.cancelledHandover,
    this.cancelledAgent,
    this.cancelledReport,
    this.productWeight,
    this.trackingCode,
    this.percelType,
    this.isExchange,
    this.reschedule,
    this.helpNumber,
    this.orderType,
    this.secondaryPhone,
    this.codType,
    this.salePrice,
    this.invoiceId,
    this.verifyToken,
    this.verifyStatus,
    this.editLimit,
    this.status,
    this.orderlevel,
    this.createdAt,
    this.updatedAt,
    this.deliveryItem,
    this.deliveryService,
    this.merchant,
    this.division,
    this.district,
    this.area,
    this.union,
    this.supports,
  });

  factory QuickTechDashboardRes.fromJson(Map<String, dynamic> json) {
    return QuickTechDashboardRes(
      id: DataParser.toInt(json['id']),
      areaId: DataParser.toStringValue(json['area_id']),
      divisionId: DataParser.toStringValue(json['division_id']),
      upDistrictId: DataParser.toStringValue(json['up_district_id']),
      reciveZone: DataParser.toStringValue(json['reciveZone']) ?? json['reciveZone'],
      invoiceNo: DataParser.toStringValue(json['invoiceNo']) ?? json['invoiceNo'],
      merchantId: DataParser.toStringValue(json['merchantId']),
      paymentInvoice: json['paymentInvoice'],
      cod: DataParser.toStringValue(json['cod']),
      merchantAmount: DataParser.toStringValue(json['merchantAmount']),
      merchantDue: DataParser.toStringValue(json['merchantDue']),
      merchantpayStatus: json['merchantpayStatus'],
      merchantPaid: DataParser.toStringValue(json['merchantPaid']),
      recipientName: DataParser.toStringValue(json['recipientName']),
      recipientAddress: DataParser.toStringValue(json['recipientAddress']),
      recipientPhone: DataParser.toStringValue(json['recipientPhone']),
      senderName: json['senderName'],
      senderPhone: json['senderPhone'],
      note: DataParser.toStringValue(json['note']),
      deliveryCharge: DataParser.toStringValue(json['deliveryCharge']),
      deliveryArea: DataParser.toStringValue(json['deliveryArea']),
      codCharge: json['codCharge'],
      productPrice: json['productPrice'],
      deliverymanId: json['deliverymanId'],
      deliverymanAmount: json['deliverymanAmount'],
      dPayinvoice: json['dPayinvoice'],
      dCommisionPayStatus: json['dCommisionPayStatus'],
      deliverymanPaystatus: json['deliverymanPaystatus'],
      pickupmanId: json['pickupmanId'],
      pickupagentId: json['pickupagentId'],
      pickupagentAmount: json['pickupagentAmount'],
      pickupagentPaystatus: json['pickupagentPaystatus'],
      pickupaPayinvoice: json['pickupaPayinvoice'],
      agentId: json['agentId'],
      courierId: json['courierId'],
      courierMetadata: json['courierMetadata'],
      agentAmount: json['agentAmount'],
      aPayinvoice: json['aPayinvoice'],
      agentPaystatus: json['agentPaystatus'],
      cancelledHandover: json['cancelled_handover'],
      cancelledAgent: json['cancelled_agent'],
      cancelledReport: json['cancelled_report'],
      productWeight: DataParser.toStringValue(json['productWeight']),
      trackingCode: DataParser.toStringValue(json['trackingCode']),
      percelType: DataParser.toStringValue(json['percelType']),
      isExchange: DataParser.toStringValue(json['isExchange']),
      reschedule: json['reschedule'],
      helpNumber: json['helpNumber'],
      orderType: DataParser.toStringValue(json['orderType']),
      secondaryPhone: json['secondaryPhone'],
      codType: DataParser.toStringValue(json['codType']),
      salePrice: json['sale_price'],
      invoiceId: json['invoice_id'],
      verifyToken: json['verifyToken'],
      verifyStatus: DataParser.toStringValue(json['verifyStatus']),
      editLimit: json['editLimit'],
      status: DataParser.toStringValue(json['status']),
      orderlevel: json['orderlevel'],
      createdAt: DataParser.toStringValue(json['created_at']),
      updatedAt: DataParser.toStringValue(json['updated_at']),
      deliveryItem: DataParser.toStringValue(json['deliveryItem']),
      deliveryService: DataParser.toStringValue(json['deliveryService']),
      merchant: json['merchant'] != null
          ? Merchant.fromJson(json['merchant'])
          : null,
      division: json['division'],
      district: json['district'] != null
          ? DistrictsModel.fromJson(json['district'])
          : null,
      area: json['area'] != null ? AreaList.fromJson(json['area']) : null,
      union: json['union'],
      supports: json['supports'] != null
          ? List<dynamic>.from(json['supports'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['area_id'] = areaId;
    map['division_id'] = divisionId;
    map['up_district_id'] = upDistrictId;
    map['reciveZone'] = reciveZone;
    map['invoiceNo'] = invoiceNo;
    map['merchantId'] = merchantId;
    map['paymentInvoice'] = paymentInvoice;
    map['cod'] = cod;
    map['merchantAmount'] = merchantAmount;
    map['merchantDue'] = merchantDue;
    map['merchantpayStatus'] = merchantpayStatus;
    map['merchantPaid'] = merchantPaid;
    map['recipientName'] = recipientName;
    map['recipientAddress'] = recipientAddress;
    map['recipientPhone'] = recipientPhone;
    map['senderName'] = senderName;
    map['senderPhone'] = senderPhone;
    map['note'] = note;
    map['deliveryCharge'] = deliveryCharge;
    map['deliveryArea'] = deliveryArea;
    map['codCharge'] = codCharge;
    map['productPrice'] = productPrice;
    map['deliverymanId'] = deliverymanId;
    map['deliverymanAmount'] = deliverymanAmount;
    map['dPayinvoice'] = dPayinvoice;
    map['dCommisionPayStatus'] = dCommisionPayStatus;
    map['deliverymanPaystatus'] = deliverymanPaystatus;
    map['pickupmanId'] = pickupmanId;
    map['pickupagentId'] = pickupagentId;
    map['pickupagentAmount'] = pickupagentAmount;
    map['pickupagentPaystatus'] = pickupagentPaystatus;
    map['pickupaPayinvoice'] = pickupaPayinvoice;
    map['agentId'] = agentId;
    map['courierId'] = courierId;
    map['courierMetadata'] = courierMetadata;
    map['agentAmount'] = agentAmount;
    map['aPayinvoice'] = aPayinvoice;
    map['agentPaystatus'] = agentPaystatus;
    map['cancelled_handover'] = cancelledHandover;
    map['cancelled_agent'] = cancelledAgent;
    map['cancelled_report'] = cancelledReport;
    map['productWeight'] = productWeight;
    map['trackingCode'] = trackingCode;
    map['percelType'] = percelType;
    map['isExchange'] = isExchange;
    map['reschedule'] = reschedule;
    map['helpNumber'] = helpNumber;
    map['orderType'] = orderType;
    map['secondaryPhone'] = secondaryPhone;
    map['codType'] = codType;
    map['sale_price'] = salePrice;
    map['invoice_id'] = invoiceId;
    map['verifyToken'] = verifyToken;
    map['verifyStatus'] = verifyStatus;
    map['editLimit'] = editLimit;
    map['status'] = status;
    map['orderlevel'] = orderlevel;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    map['deliveryItem'] = deliveryItem;
    map['deliveryService'] = deliveryService;
    if (merchant != null) map['merchant'] = merchant!.toJson();
    map['division'] = division;
    if (district != null) map['district'] = district!.toJson();
    if (area != null) map['area'] = area!.toJson();
    map['union'] = union;
    if (supports != null) map['supports'] = supports;
    return map;
  }
}

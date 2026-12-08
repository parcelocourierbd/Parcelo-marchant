import 'package:percelo_merchant/GlobalUtils/data_parser.dart';

class ParcelModel {
  final bool? success;
  final int? count;
  final List<Parcels>? parcels;

  ParcelModel({
    this.success,
    this.count,
    this.parcels,
  });

  ParcelModel.fromJson(Map<String, dynamic> json)
    : success = DataParser.toBool(json['success']),
      count = DataParser.toInt(json['count']),
      parcels = (json['parcels'] as List?)?.map((dynamic e) => Parcels.fromJson(e as Map<String,dynamic>)).toList();

  Map<String, dynamic> toJson() => {
    'success' : success,
    'count' : count,
    'parcels' : parcels?.map((e) => e.toJson()).toList()
  };
}

class Parcels {
  final int? id;
  final String? areaId;
  final dynamic divisionId;
  final String? upDistrictId;
  final dynamic reciveZone;
  final dynamic invoiceNo;
  final String? merchantId;
  final dynamic paymentInvoice;
  final String? cod;
  final String? merchantAmount;
  final String? merchantDue;
  final dynamic merchantpayStatus;
  final String? merchantPaid;
  final String? recipientName;
  final String? recipientAddress;
  final String? recipientPhone;
  final dynamic senderName;
  final dynamic senderPhone;
  final dynamic note;
  final String? deliveryCharge;
  final String? deliveryArea;
  final String? codCharge;
  final dynamic productPrice;
  final dynamic deliverymanId;
  final dynamic deliverymanAmount;
  final dynamic dPayinvoice;
  final dynamic dCommisionPayStatus;
  final dynamic deliverymanPaystatus;
  final dynamic pickupmanId;
  final dynamic pickupagentId;
  final dynamic pickupagentAmount;
  final dynamic pickupagentPaystatus;
  final dynamic pickupaPayinvoice;
  final dynamic agentId;
  final dynamic centralhubID;
  final dynamic courierId;
  final dynamic courierMetadata;
  final dynamic agentAmount;
  final dynamic aPayinvoice;
  final dynamic agentPaystatus;
  final dynamic cancelledHandover;
  final dynamic cancelledAgent;
  final dynamic cancelledReport;
  final String? productWeight;
  final String? trackingCode;
  final String? lot;
  final dynamic percelType;
  final String? isExchange;
  final dynamic reschedule;
  final dynamic helpNumber;
  final String? orderType;
  final dynamic secondaryPhone;
  final String? codType;
  final dynamic salePrice;
  final dynamic invoiceId;
  final dynamic verifyToken;
  final String? verifyStatus;
  final dynamic editLimit;
  final String? checkedStatus;
  final String? status;
  final dynamic vehicleId;
  final dynamic orderlevel;
  final String? createdAt;
  final String? updatedAt;
  final String? deliveryItem;
  final String? deliveryService;
  final Merchant? merchant;
  final dynamic division;
  final District? district;
  final Area? area;
  final dynamic union;
  final List<dynamic>? supports;
  final List<Lots>? lots;

  Parcels({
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
    this.centralhubID,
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
    this.lot,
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
    this.checkedStatus,
    this.status,
    this.vehicleId,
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
    this.lots,
  });

  Parcels.fromJson(Map<String, dynamic> json)
    : id = DataParser.toInt(json['id']),
      areaId = DataParser.toStringValue(json['area_id']),
      divisionId = DataParser.toStringValue(json['division_id']) ?? json['division_id'],
      upDistrictId = DataParser.toStringValue(json['up_district_id']),
      reciveZone = DataParser.toStringValue(json['reciveZone']) ?? json['reciveZone'],
      invoiceNo = DataParser.toStringValue(json['invoiceNo']) ?? json['invoiceNo'],
      merchantId = DataParser.toStringValue(json['merchantId']),
      paymentInvoice = DataParser.toStringValue(json['paymentInvoice']) ?? json['paymentInvoice'],
      cod = DataParser.toStringValue(json['cod']),
      merchantAmount = DataParser.toStringValue(json['merchantAmount']),
      merchantDue = DataParser.toStringValue(json['merchantDue']),
      merchantpayStatus = DataParser.toStringValue(json['merchantpayStatus']) ?? json['merchantpayStatus'],
      merchantPaid = DataParser.toStringValue(json['merchantPaid']),
      recipientName = DataParser.toStringValue(json['recipientName']),
      recipientAddress = DataParser.toStringValue(json['recipientAddress']),
      recipientPhone = DataParser.toStringValue(json['recipientPhone']),
      senderName = DataParser.toStringValue(json['senderName']) ?? json['senderName'],
      senderPhone = DataParser.toStringValue(json['senderPhone']) ?? json['senderPhone'],
      note = DataParser.toStringValue(json['note']) ?? json['note'],
      deliveryCharge = DataParser.toStringValue(json['deliveryCharge']),
      deliveryArea = DataParser.toStringValue(json['deliveryArea']),
      codCharge = DataParser.toStringValue(json['codCharge']),
      productPrice = DataParser.toStringValue(json['productPrice']) ?? json['productPrice'],
      deliverymanId = DataParser.toStringValue(json['deliverymanId']) ?? json['deliverymanId'],
      deliverymanAmount = DataParser.toStringValue(json['deliverymanAmount']) ?? json['deliverymanAmount'],
      dPayinvoice = json['dPayinvoice'],
      dCommisionPayStatus = json['dCommisionPayStatus'],
      deliverymanPaystatus = json['deliverymanPaystatus'],
      pickupmanId = json['pickupmanId'],
      pickupagentId = json['pickupagentId'],
      pickupagentAmount = json['pickupagentAmount'],
      pickupagentPaystatus = json['pickupagentPaystatus'],
      pickupaPayinvoice = json['pickupaPayinvoice'],
      agentId = json['agentId'],
      centralhubID = json['centralhubID'],
      courierId = json['courierId'],
      courierMetadata = json['courierMetadata'],
      agentAmount = json['agentAmount'],
      aPayinvoice = json['aPayinvoice'],
      agentPaystatus = json['agentPaystatus'],
      cancelledHandover = json['cancelled_handover'],
      cancelledAgent = json['cancelled_agent'],
      cancelledReport = json['cancelled_report'],
      productWeight = DataParser.toStringValue(json['productWeight']),
      trackingCode = DataParser.toStringValue(json['trackingCode']),
      lot = DataParser.toStringValue(json['lot']),
      percelType = DataParser.toStringValue(json['percelType']) ?? json['percelType'],
      isExchange = DataParser.toStringValue(json['isExchange']),
      reschedule = json['reschedule'],
      helpNumber = json['helpNumber'],
      orderType = DataParser.toStringValue(json['orderType']),
      secondaryPhone = json['secondaryPhone'],
      codType = DataParser.toStringValue(json['codType']),
      salePrice = json['sale_price'],
      invoiceId = json['invoice_id'],
      verifyToken = json['verifyToken'],
      verifyStatus = DataParser.toStringValue(json['verifyStatus']),
      editLimit = json['editLimit'],
      checkedStatus = DataParser.toStringValue(json['checked_status']),
      status = DataParser.toStringValue(json['status']),
      vehicleId = json['vehicle_id'],
      orderlevel = json['orderlevel'],
      createdAt = DataParser.toStringValue(json['created_at']),
      updatedAt = DataParser.toStringValue(json['updated_at']),
      deliveryItem = DataParser.toStringValue(json['deliveryItem']),
      deliveryService = DataParser.toStringValue(json['deliveryService']),
      merchant = (json['merchant'] as Map<String,dynamic>?) != null ? Merchant.fromJson(json['merchant'] as Map<String,dynamic>) : null,
      division = json['division'],
      district = (json['district'] as Map<String,dynamic>?) != null ? District.fromJson(json['district'] as Map<String,dynamic>) : null,
      area = (json['area'] as Map<String,dynamic>?) != null ? Area.fromJson(json['area'] as Map<String,dynamic>) : null,
      union = json['union'],
      supports = json['supports'] as List?,
      lots = (json['lots'] as List?)?.map((dynamic e) => Lots.fromJson(e as Map<String,dynamic>)).toList();

  Map<String, dynamic> toJson() => {
    'id' : id,
    'area_id' : areaId,
    'division_id' : divisionId,
    'up_district_id' : upDistrictId,
    'reciveZone' : reciveZone,
    'invoiceNo' : invoiceNo,
    'merchantId' : merchantId,
    'paymentInvoice' : paymentInvoice,
    'cod' : cod,
    'merchantAmount' : merchantAmount,
    'merchantDue' : merchantDue,
    'merchantpayStatus' : merchantpayStatus,
    'merchantPaid' : merchantPaid,
    'recipientName' : recipientName,
    'recipientAddress' : recipientAddress,
    'recipientPhone' : recipientPhone,
    'senderName' : senderName,
    'senderPhone' : senderPhone,
    'note' : note,
    'deliveryCharge' : deliveryCharge,
    'deliveryArea' : deliveryArea,
    'codCharge' : codCharge,
    'productPrice' : productPrice,
    'deliverymanId' : deliverymanId,
    'deliverymanAmount' : deliverymanAmount,
    'dPayinvoice' : dPayinvoice,
    'dCommisionPayStatus' : dCommisionPayStatus,
    'deliverymanPaystatus' : deliverymanPaystatus,
    'pickupmanId' : pickupmanId,
    'pickupagentId' : pickupagentId,
    'pickupagentAmount' : pickupagentAmount,
    'pickupagentPaystatus' : pickupagentPaystatus,
    'pickupaPayinvoice' : pickupaPayinvoice,
    'agentId' : agentId,
    'centralhubID' : centralhubID,
    'courierId' : courierId,
    'courierMetadata' : courierMetadata,
    'agentAmount' : agentAmount,
    'aPayinvoice' : aPayinvoice,
    'agentPaystatus' : agentPaystatus,
    'cancelled_handover' : cancelledHandover,
    'cancelled_agent' : cancelledAgent,
    'cancelled_report' : cancelledReport,
    'productWeight' : productWeight,
    'trackingCode' : trackingCode,
    'lot' : lot,
    'percelType' : percelType,
    'isExchange' : isExchange,
    'reschedule' : reschedule,
    'helpNumber' : helpNumber,
    'orderType' : orderType,
    'secondaryPhone' : secondaryPhone,
    'codType' : codType,
    'sale_price' : salePrice,
    'invoice_id' : invoiceId,
    'verifyToken' : verifyToken,
    'verifyStatus' : verifyStatus,
    'editLimit' : editLimit,
    'checked_status' : checkedStatus,
    'status' : status,
    'vehicle_id' : vehicleId,
    'orderlevel' : orderlevel,
    'created_at' : createdAt,
    'updated_at' : updatedAt,
    'deliveryItem' : deliveryItem,
    'deliveryService' : deliveryService,
    'merchant' : merchant?.toJson(),
    'division' : division,
    'district' : district?.toJson(),
    'area' : area?.toJson(),
    'union' : union,
    'supports' : supports,
    'lots' : lots?.map((e) => e.toJson()).toList()
  };
}

class Merchant {
  final int? id;
  final String? userType;
  final String? firstName;
  final dynamic lastName;
  final dynamic username;
  final String? companyName;
  final dynamic pickLocation;
  final String? phoneNumber;
  final dynamic secondaryNumber;
  final String? emailAddress;
  final String? apiToken;
  final String? pickupDivision;
  final String? pickupDistrict;
  final String? pickuparea;
  final dynamic pickupPreference;
  final dynamic socialLink;
  final dynamic paymentMethod;
  final dynamic paymentmode;
  final dynamic withdrawal;
  final dynamic nameOfBank;
  final dynamic bankBranch;
  final dynamic bankAcHolder;
  final dynamic bankAcNo;
  final dynamic routingNumber;
  final dynamic bkashNumber;
  final dynamic roketNumber;
  final dynamic nogodNumber;
  final dynamic balance;
  final String? passwordReset;
  final String? logo;
  final String? agree;
  final String? verifyToken;
  final String? approval;
  final String? status;
  final String? createdAt;
  final String? updatedAt;

  Merchant({
    this.id,
    this.userType,
    this.firstName,
    this.lastName,
    this.username,
    this.companyName,
    this.pickLocation,
    this.phoneNumber,
    this.secondaryNumber,
    this.emailAddress,
    this.apiToken,
    this.pickupDivision,
    this.pickupDistrict,
    this.pickuparea,
    this.pickupPreference,
    this.socialLink,
    this.paymentMethod,
    this.paymentmode,
    this.withdrawal,
    this.nameOfBank,
    this.bankBranch,
    this.bankAcHolder,
    this.bankAcNo,
    this.routingNumber,
    this.bkashNumber,
    this.roketNumber,
    this.nogodNumber,
    this.balance,
    this.passwordReset,
    this.logo,
    this.agree,
    this.verifyToken,
    this.approval,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  Merchant.fromJson(Map<String, dynamic> json)
    : id = DataParser.toInt(json['id']),
      userType = DataParser.toStringValue(json['userType']),
      firstName = DataParser.toStringValue(json['firstName']),
      lastName = DataParser.toStringValue(json['lastName']) ?? json['lastName'],
      username = DataParser.toStringValue(json['username']) ?? json['username'],
      companyName = DataParser.toStringValue(json['companyName']),
      pickLocation = DataParser.toStringValue(json['pickLocation']) ?? json['pickLocation'],
      phoneNumber = DataParser.toStringValue(json['phoneNumber']),
      secondaryNumber = DataParser.toStringValue(json['secondaryNumber']) ?? json['secondaryNumber'],
      emailAddress = DataParser.toStringValue(json['emailAddress']),
      apiToken = DataParser.toStringValue(json['api_token']),
      pickupDivision = DataParser.toStringValue(json['pickupDivision']),
      pickupDistrict = DataParser.toStringValue(json['pickupDistrict']),
      pickuparea = DataParser.toStringValue(json['pickuparea']),
      pickupPreference = json['pickupPreference'],
      socialLink = json['socialLink'],
      paymentMethod = json['paymentMethod'],
      paymentmode = json['paymentmode'],
      withdrawal = json['withdrawal'],
      nameOfBank = json['nameOfBank'],
      bankBranch = json['bankBranch'],
      bankAcHolder = json['bankAcHolder'],
      bankAcNo = json['bankAcNo'],
      routingNumber = json['routingNumber'],
      bkashNumber = json['bkashNumber'],
      roketNumber = json['roketNumber'],
      nogodNumber = json['nogodNumber'],
      balance = json['balance'],
      passwordReset = DataParser.toStringValue(json['passwordReset']),
      logo = DataParser.toStringValue(json['logo']),
      agree = DataParser.toStringValue(json['agree']),
      verifyToken = DataParser.toStringValue(json['verifyToken']),
      approval = DataParser.toStringValue(json['approval']),
      status = DataParser.toStringValue(json['status']),
      createdAt = DataParser.toStringValue(json['created_at']),
      updatedAt = DataParser.toStringValue(json['updated_at']);

  Map<String, dynamic> toJson() => {
    'id' : id,
    'userType' : userType,
    'firstName' : firstName,
    'lastName' : lastName,
    'username' : username,
    'companyName' : companyName,
    'pickLocation' : pickLocation,
    'phoneNumber' : phoneNumber,
    'secondaryNumber' : secondaryNumber,
    'emailAddress' : emailAddress,
    'api_token' : apiToken,
    'pickupDivision' : pickupDivision,
    'pickupDistrict' : pickupDistrict,
    'pickuparea' : pickuparea,
    'pickupPreference' : pickupPreference,
    'socialLink' : socialLink,
    'paymentMethod' : paymentMethod,
    'paymentmode' : paymentmode,
    'withdrawal' : withdrawal,
    'nameOfBank' : nameOfBank,
    'bankBranch' : bankBranch,
    'bankAcHolder' : bankAcHolder,
    'bankAcNo' : bankAcNo,
    'routingNumber' : routingNumber,
    'bkashNumber' : bkashNumber,
    'roketNumber' : roketNumber,
    'nogodNumber' : nogodNumber,
    'balance' : balance,
    'passwordReset' : passwordReset,
    'logo' : logo,
    'agree' : agree,
    'verifyToken' : verifyToken,
    'approval' : approval,
    'status' : status,
    'created_at' : createdAt,
    'updated_at' : updatedAt
  };
}

class District {
  final int? id;
  final String? divisionId;
  final dynamic deliverychargeId;
  final String? name;
  final String? bnName;
  final String? lat;
  final String? lon;
  final String? url;
  final String? status;
  final String? createdAt;
  final String? updatedAt;

  District({
    this.id,
    this.divisionId,
    this.deliverychargeId,
    this.name,
    this.bnName,
    this.lat,
    this.lon,
    this.url,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  District.fromJson(Map<String, dynamic> json)
    : id = DataParser.toInt(json['id']),
      divisionId = DataParser.toStringValue(json['division_id']),
      deliverychargeId = DataParser.toStringValue(json['deliverycharge_id']) ?? json['deliverycharge_id'],
      name = DataParser.toStringValue(json['name']),
      bnName = DataParser.toStringValue(json['bn_name']),
      lat = DataParser.toStringValue(json['lat']),
      lon = DataParser.toStringValue(json['lon']),
      url = DataParser.toStringValue(json['url']),
      status = DataParser.toStringValue(json['status']),
      createdAt = DataParser.toStringValue(json['created_at']),
      updatedAt = DataParser.toStringValue(json['updated_at']);

  Map<String, dynamic> toJson() => {
    'id' : id,
    'division_id' : divisionId,
    'deliverycharge_id' : deliverychargeId,
    'name' : name,
    'bn_name' : bnName,
    'lat' : lat,
    'lon' : lon,
    'url' : url,
    'status' : status,
    'created_at' : createdAt,
    'updated_at' : updatedAt
  };
}

class Area {
  final int? id;
  final String? districtId;
  final String? name;
  final String? bnName;
  final String? url;
  final String? status;
  final String? createdAt;
  final String? updatedAt;

  Area({
    this.id,
    this.districtId,
    this.name,
    this.bnName,
    this.url,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  Area.fromJson(Map<String, dynamic> json)
    : id = DataParser.toInt(json['id']),
      districtId = DataParser.toStringValue(json['district_id']),
      name = DataParser.toStringValue(json['name']),
      bnName = DataParser.toStringValue(json['bn_name']),
      url = DataParser.toStringValue(json['url']),
      status = DataParser.toStringValue(json['status']),
      createdAt = DataParser.toStringValue(json['created_at']),
      updatedAt = DataParser.toStringValue(json['updated_at']);

  Map<String, dynamic> toJson() => {
    'id' : id,
    'district_id' : districtId,
    'name' : name,
    'bn_name' : bnName,
    'url' : url,
    'status' : status,
    'created_at' : createdAt,
    'updated_at' : updatedAt
  };
}

class Lots {
  final int? id;
  final String? parcelId;
  final String? lotNo;

  Lots({
    this.id,
    this.parcelId,
    this.lotNo,
  });

  Lots.fromJson(Map<String, dynamic> json)
    : id = DataParser.toInt(json['id']),
      parcelId = DataParser.toStringValue(json['parcel_id']),
      lotNo = DataParser.toStringValue(json['lot_no']);

  Map<String, dynamic> toJson() => {
    'id' : id,
    'parcel_id' : parcelId,
    'lot_no' : lotNo
  };
}

// ignore_for_file: file_names

class ParcelDetailModel {
  bool? success;
  String? message;
  Data? data;
  List<ParcelNotes>? parcelNotes;

  ParcelDetailModel({this.success, this.message, this.data, this.parcelNotes});

  factory ParcelDetailModel.fromJson(Map<String, dynamic> json) => ParcelDetailModel(
    success: json['success'],
    message: json['message'],
    data: json['data'] != null ? Data.fromJson(json['data']) : null,
    parcelNotes: json['parcel_notes'] != null
        ? List<ParcelNotes>.from(
        json['parcel_notes'].map((x) => ParcelNotes.fromJson(x)))
        : null,
  );

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    'data': data?.toJson(),
    'parcel_notes': parcelNotes?.map((x) => x.toJson()).toList(),
  };
}

class Data {
  dynamic title;
  dynamic zoneName;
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
  dynamic note;
  dynamic deliveryCharge;
  dynamic codCharge;
  dynamic productPrice;
  dynamic deliverymanId;
  dynamic agentId;
  dynamic productWeight;
  dynamic trackingCode;
  dynamic percelType;
  dynamic helpNumber;
  dynamic reciveZone;
  dynamic orderType;
  dynamic codType;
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
    this.title,
    this.zoneName,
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
    this.note,
    this.deliveryCharge,
    this.codCharge,
    this.productPrice,
    this.deliverymanId,
    this.agentId,
    this.productWeight,
    this.trackingCode,
    this.percelType,
    this.helpNumber,
    this.reciveZone,
    this.orderType,
    this.codType,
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

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    title: json['title'],
    zoneName: json['zonename'],
    id: json['id'],
    invoiceNo: json['invoiceNo'],
    merchantId: json['merchantId'],
    paymentInvoice: json['paymentInvoice'],
    cod: json['cod'],
    merchantAmount: json['merchantAmount'],
    merchantDue: json['merchantDue'],
    merchantpayStatus: json['merchantpayStatus'],
    merchantPaid: json['merchantPaid'],
    recipientName: json['recipientName'],
    recipientAddress: json['recipientAddress'],
    recipientPhone: json['recipientPhone'],
    note: json['note'],
    deliveryCharge: json['deliveryCharge'],
    codCharge: json['codCharge'],
    productPrice: json['productPrice'],
    deliverymanId: json['deliverymanId'],
    agentId: json['agentId'],
    productWeight: json['productWeight'],
    trackingCode: json['trackingCode'],
    percelType: json['percelType'],
    helpNumber: json['helpNumber'],
    reciveZone: json['reciveZone'],
    orderType: json['orderType'],
    codType: json['codType'],
    status: json['status'],
    createdAt: json['created_at'],
    updatedAt: json['updated_at'],
    firstName: json['firstName'],
    lastName: json['lastName'],
    phoneNumber: json['phoneNumber'],
    emailAddress: json['emailAddress'],
    companyName: json['companyName'],
    mstatus: json['mstatus'],
    mid: json['mid'],
  );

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
    'note': note,
    'deliveryCharge': deliveryCharge,
    'codCharge': codCharge,
    'productPrice': productPrice,
    'deliverymanId': deliverymanId,
    'agentId': agentId,
    'productWeight': productWeight,
    'trackingCode': trackingCode,
    'percelType': percelType,
    'helpNumber': helpNumber,
    'reciveZone': reciveZone,
    'orderType': orderType,
    'codType': codType,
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

class ParcelNotes {
  dynamic id;
  dynamic parcelId;
  dynamic note;
  dynamic createdAt;
  dynamic updatedAt;
  dynamic noteTitle;

  ParcelNotes({this.id, this.parcelId, this.note, this.createdAt, this.updatedAt, this.noteTitle});

  factory ParcelNotes.fromJson(Map<String, dynamic> json) => ParcelNotes(
    id: json['id'],
    parcelId: json['parcelId'],
    note: json['note'],
    createdAt: json['created_at'],
    updatedAt: json['updated_at'],
    noteTitle: json['noteTitle'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'parcelId': parcelId,
    'note': note,
    'created_at': createdAt,
    'updated_at': updatedAt,
    'noteTitle': noteTitle,
  };
}

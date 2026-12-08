import 'package:percelo_merchant/GlobalUtils/data_parser.dart';

class MerchantDashboardModel {
  int? placepercel;
  int? pendingParcel;
  int? inreview;
  int? deliveredParcel;
  int? partialDelivered;
  int? cancelParcel;
  int? collectAmount;
  int? totalPaid;
  int? parcelReturn;
  int? totalHold;
  int? totalAmount;
  int? merchantUnpaid;
  int? merchantPaid;
  int? returnmerchant;
  int? totalPicked;
  int? receivedLocalHub;
  int? onTheWayDeliveryHub;
  int? receivedDeliveryHub;
  int? onTheWayDelivery;
  int? returnPending;
  int? rescheduled;
  int? deliveredParcelAmt;
  int? cancelParcelAmt;
  int? pendingParcelAmt;
  int? deliverdparcelCount;
  int? cancelparcelCount;
  int? pendingparcelCount;
  int? totalCount;
  int? totalAmt;

  MerchantDashboardModel({
    this.placepercel,
    this.pendingParcel,
    this.deliveredParcel,
    this.partialDelivered,
    this.cancelParcel,
    this.collectAmount,
    this.totalPaid,
    this.parcelReturn,
    this.totalHold,
    this.totalAmount,
    this.merchantUnpaid,
    this.merchantPaid,
    this.returnmerchant,
    this.totalPicked,
    this.receivedLocalHub,
    this.onTheWayDeliveryHub,
    this.receivedDeliveryHub,
    this.onTheWayDelivery,
    this.returnPending,
    this.rescheduled,
    this.deliveredParcelAmt,
    this.cancelParcelAmt,
    this.pendingParcelAmt,
    this.pendingparcelCount,
    this.totalCount,
    this.cancelparcelCount,
    this.deliverdparcelCount,
    this.totalAmt,
    this.inreview,
  });

  factory MerchantDashboardModel.fromJson(Map<String, dynamic> json) {
    return MerchantDashboardModel(
      placepercel: DataParser.toInt(json['placepercel']),
      inreview: DataParser.toInt(json['inreview']),
      pendingParcel: DataParser.toInt(json['pendingparcel']),
      deliveredParcel: DataParser.toInt(json['deliverdparcel']),
      partialDelivered: DataParser.toInt(json['partialdelivered']),
      cancelparcelCount: DataParser.toInt(json['cancelparcelCount']),
      cancelParcel: DataParser.toInt(json['cancelparcel']),
      pendingparcelCount: DataParser.toInt(json['pendingparcelCount']),
      collectAmount: DataParser.toInt(json['collectAmount']),
      totalPaid: DataParser.toInt(json['totalPaid']),
      parcelReturn: DataParser.toInt(json['parcelReturn']),
      totalHold: DataParser.toInt(json['hold']),
      totalAmount: DataParser.toInt(json['totalAmount']),
      returnmerchant: DataParser.toInt(json['returnmerchant']),
      merchantUnpaid: DataParser.toInt(json['merchantUnpaid']),
      merchantPaid: DataParser.toInt(json['merchantPaid']),
      totalPicked: DataParser.toInt(json['totalpicked']),
      deliverdparcelCount: DataParser.toInt(json['deliverdparcelCount']),
      receivedLocalHub: DataParser.toInt(json['receivedlocalhub']),
      onTheWayDeliveryHub: DataParser.toInt(json['onthewaydeliveryhub']),
      receivedDeliveryHub: DataParser.toInt(json['receiveddeliveryhub']),
      onTheWayDelivery: DataParser.toInt(json['onthewaydelivery']),
      returnPending: DataParser.toInt(json['returnpending']),
      rescheduled: DataParser.toInt(json['rescheduled']),
      deliveredParcelAmt: DataParser.toInt(json['deliverdparcelAmt']),
      cancelParcelAmt: DataParser.toInt(json['cancelparcelAmt']),
      pendingParcelAmt: DataParser.toInt(json['pendingparcelAmt']),
      totalCount: DataParser.toInt(json['totalCount']),
      totalAmt: DataParser.toInt(json['totalAmt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'placepercel': placepercel,
      'pendingparcel': pendingParcel,
      'deliverdparcel': deliveredParcel,
      'partialdelivered': partialDelivered,
      'cancelparcel': cancelParcel,
      'collectAmount': collectAmount,
      'totalPaid': totalPaid,
      'cancelparcelCount': cancelparcelCount,
      'parcelReturn': parcelReturn,
      'hold': totalHold,
      'pendingparcelCount': pendingparcelCount,
      'totalAmount': totalAmount,
      'deliverdparcelCount': deliverdparcelCount,
      'returnmerchant': returnmerchant,
      'merchantUnpaid': merchantUnpaid,
      'merchantPaid': merchantPaid,
      'totalpicked': totalPicked,
      'receivedlocalhub': receivedLocalHub,
      'onthewaydeliveryhub': onTheWayDeliveryHub,
      'receiveddeliveryhub': receivedDeliveryHub,
      'onthewaydelivery': onTheWayDelivery,
      'returnpending': returnPending,
      'rescheduled': rescheduled,
      'deliverdparcelAmt': deliveredParcelAmt,
      'cancelparcelAmt': cancelParcelAmt,
      'pendingparcelAmt': pendingParcelAmt,
      'totalCount': totalCount,
      'totalAmt': totalAmt,
      'inreview': inreview,
    };
  }
}

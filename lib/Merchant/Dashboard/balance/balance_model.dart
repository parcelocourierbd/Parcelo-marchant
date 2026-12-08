class BalanceModel {
  int? totalamount;
  String? merchantUnPaid;
  String? merchantPaid;
  String? deliverycharge;
  String? codcharge;
  String? delivered;
  String? cancelled;
  String? merchantdue;
  List<int>? parcelIds;

  BalanceModel(
      {this.totalamount,
        this.merchantUnPaid,
        this.merchantPaid,
        this.deliverycharge,
        this.codcharge,
        this.delivered,
        this.cancelled,
        this.merchantdue,
        this.parcelIds});

  BalanceModel.fromJson(Map<String, dynamic> json) {
    totalamount = json['totalamount'];
    merchantUnPaid = json['merchantUnPaid'].toString();
    merchantPaid = json['merchantPaid'].toString();
    deliverycharge = json['deliverycharge'].toString();
    codcharge = json['codcharge'].toString();
    delivered = json['delivered'].toString();
    cancelled = json['cancelled'].toString();
    merchantdue = json['merchantdue'].toString();
    parcelIds = json['parcelIds'].cast<int>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['totalamount'] = totalamount;
    data['merchantUnPaid'] = merchantUnPaid;
    data['merchantPaid'] = merchantPaid;
    data['deliverycharge'] = deliverycharge;
    data['codcharge'] = codcharge;
    data['delivered'] = delivered;
    data['cancelled'] = cancelled;
    data['merchantdue'] = merchantdue;
    data['parcelIds'] = parcelIds;
    return data;
  }
}

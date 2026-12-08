class QuickTechPricingModel {
  QuickTechPricingModel({
      this.success, 
      this.prices,});

  QuickTechPricingModel.fromJson(dynamic json) {
    success = json['success'];
    if (json['prices'] != null) {
      prices = [];
      json['prices'].forEach((v) {
        prices?.add(Prices.fromJson(v));
      });
    }
  }
  bool? success;
  List<Prices>? prices;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = success;
    if (prices != null) {
      map['prices'] = prices?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

class Prices {
  Prices({
      this.id, 
      this.image, 
      this.price, 
      this.name, 
      this.text, 
      this.status, 
      this.createdAt, 
      this.updatedAt,});

  Prices.fromJson(dynamic json) {
    id = json['id'];
    image = json['image'];
    price = json['price'];
    name = json['name'];
    text = json['text'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
  int? id;
  String? image;
  String? price;
  String? name;
  String? text;
  String? status;
  String? createdAt;
  String? updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['image'] = image;
    map['price'] = price;
    map['name'] = name;
    map['text'] = text;
    map['status'] = status;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    return map;
  }

}
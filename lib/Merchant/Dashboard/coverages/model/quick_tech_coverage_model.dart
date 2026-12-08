class QuickTechCoverageModel {
  QuickTechCoverageModel({
      this.success, 
      this.data,});

  QuickTechCoverageModel.fromJson(dynamic json) {
    success = json['success'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }
  bool? success;
  Data? data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['success'] = success;
    if (data != null) {
      map['data'] = data?.toJson();
    }
    return map;
  }

}

class Data {
  Data({
      this.currentPage, 
      this.data, 
      this.firstPageUrl, 
      this.from, 
      this.lastPage, 
      this.lastPageUrl, 
      this.links, 
      this.nextPageUrl, 
      this.path, 
      this.perPage, 
      this.prevPageUrl, 
      this.to, 
      this.total,});

  Data.fromJson(dynamic json) {
    currentPage = json['current_page'];
    if (json['data'] != null) {
      data = [];
      json['data'].forEach((v) {
        data?.add(CoverageArea.fromJson(v));
      });
    }
    firstPageUrl = json['first_page_url'];
    from = json['from'];
    lastPage = json['last_page'];
    lastPageUrl = json['last_page_url'];
    if (json['links'] != null) {
      links = [];
      json['links'].forEach((v) {
        links?.add(Links.fromJson(v));
      });
    }
    nextPageUrl = json['next_page_url'];
    path = json['path'];
    perPage = json['per_page'];
    prevPageUrl = json['prev_page_url'];
    to = json['to'];
    total = json['total'];
  }
  int? currentPage;
  List<CoverageArea>? data;
  String? firstPageUrl;
  int? from;
  int? lastPage;
  String? lastPageUrl;
  List<Links>? links;
  String? nextPageUrl;
  String? path;
  int? perPage;
  String? prevPageUrl;
  int? to;
  int? total;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['current_page'] = currentPage;
    if (data != null) {
      map['data'] = data?.map((v) => v.toJson()).toList();
    }
    map['first_page_url'] = firstPageUrl;
    map['from'] = from;
    map['last_page'] = lastPage;
    map['last_page_url'] = lastPageUrl;
    if (links != null) {
      map['links'] = links?.map((v) => v.toJson()).toList();
    }
    map['next_page_url'] = nextPageUrl;
    map['path'] = path;
    map['per_page'] = perPage;
    map['prev_page_url'] = prevPageUrl;
    map['to'] = to;
    map['total'] = total;
    return map;
  }

}

class Links {
  Links({
      this.url, 
      this.label, 
      this.active,});

  Links.fromJson(dynamic json) {
    url = json['url'];
    label = json['label'];
    active = json['active'];
  }
  String? url;
  String? label;
  bool? active;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['url'] = url;
    map['label'] = label;
    map['active'] = active;
    return map;
  }

}

class CoverageArea {
  CoverageArea({
      this.id, 
      this.district, 
      this.area, 
      this.lockdown, 
      this.areaSts, 
      this.postCode, 
      this.homeDelivery, 
      this.charge1kg, 
      this.charge2kg, 
      this.charge3kg, 
      this.codeCharge, 
      this.status, 
      this.createdAt, 
      this.updatedAt,});

  CoverageArea.fromJson(dynamic json) {
    id = json['id'];
    district = json['district'];
    area = json['area'];
    lockdown = json['lockdown'];
    areaSts = json['area_sts'];
    postCode = json['post_code'];
    homeDelivery = json['home_delivery'];
    charge1kg = json['charge_1kg'];
    charge2kg = json['charge_2kg'];
    charge3kg = json['charge_3kg'];
    codeCharge = json['code_charge'];
    status = json['status']?.toString();
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
  int? id;
  String? district;
  String? area;
  String? lockdown;
  String? areaSts;
  String? postCode;
  String? homeDelivery;
  String? charge1kg;
  String? charge2kg;
  String? charge3kg;
  String? codeCharge;
  String? status;
  String? createdAt;
  String? updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = id;
    map['district'] = district;
    map['area'] = area;
    map['lockdown'] = lockdown;
    map['area_sts'] = areaSts;
    map['post_code'] = postCode;
    map['home_delivery'] = homeDelivery;
    map['charge_1kg'] = charge1kg;
    map['charge_2kg'] = charge2kg;
    map['charge_3kg'] = charge3kg;
    map['code_charge'] = codeCharge;
    map['status'] = status;
    map['created_at'] = createdAt;
    map['updated_at'] = updatedAt;
    return map;
  }

}
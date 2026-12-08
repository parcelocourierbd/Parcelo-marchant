import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../../Network/MerchantNetwork.dart';
import '../models/districts_model.dart';
import '../models/division_model.dart';

class DistrictsService {
  Future<DistrictsModel> fetchDistricts({int? divisionId, required bool isFromRegister}) async {
    String fullUrl =
        "${MerchantNetwork.rootUrl}api/merchant/get_district_by_package_id/$divisionId";
    String registerUrl = "${MerchantNetwork.rootUrl}api/merchant/get_district/$divisionId";
    debugPrint("get District Url :: $fullUrl");

    var response = await http.get(Uri.parse(isFromRegister == true? registerUrl: fullUrl));
   var jsonData = json.decode(response.body);

    // List<DistrictsModel> districts = jsonData.map<DistrictsModel>((json) {
    //   return DistrictsModel.fromJson(json);
    // }).toList();

    return DistrictsModel.fromJson(jsonData);
  }
  Future<DivisionModel> fetchDivision() async {
    String fullUrl =
        "${MerchantNetwork.rootUrl}api/merchant/get_division";
    debugPrint("Url :: $fullUrl");

    var response = await http.get(Uri.parse(fullUrl));
  var jsonData = json.decode(response.body);

    // List<DistrictsModel> districts = jsonData.map<DistrictsModel>((json) {
    //   return DistrictsModel.fromJson(json);
    // }).toList();

    return DivisionModel.fromJson(jsonData);
  }
}

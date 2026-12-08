import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;

import '../../../Network/MerchantNetwork.dart';
import '../models/division_model.dart';

class DivisionsService {
  String fullUrl = "${MerchantNetwork.rootUrl}api/merchant/division_list";

  Future<List<DivisionModel>> fetchDivision() async {
    log(fullUrl);

    var response = await http.get(Uri.parse(fullUrl));

    log(response.statusCode.toString());
   var jsonData = json.decode(response.body);

    log(response.toString());

    List<DivisionModel> divisions = jsonData.map<DivisionModel>((json) {
      return DivisionModel.fromJson(json);
    }).toList();

    return divisions;
  }
}

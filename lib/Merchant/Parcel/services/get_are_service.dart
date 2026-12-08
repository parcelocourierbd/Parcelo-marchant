
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

import '../../../Network/MerchantNetwork.dart';
import '../models/get_area_model.dart';

class GetAreaService {
  Future<GetAreaModel> fetchGetArea({int ?districtId}) async {
    String fullUrl = "${MerchantNetwork.rootUrl}api/merchant/get_area/$districtId";
    debugPrint('Url ::: $fullUrl');
    var response = await http.get(
      Uri.parse(fullUrl),
    );
    return getAreaModelFromJson(response.body.toString());
  }
}

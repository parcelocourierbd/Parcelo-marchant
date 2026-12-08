import 'dart:convert';
import 'dart:developer';
import 'package:percelo_merchant/Models/charge_model.dart';
import 'package:percelo_merchant/Network/MerchantNetwork.dart';
import 'package:percelo_merchant/core/secure_store.dart';
import 'package:http/http.dart' as http;

Future<ChargeCalculateModel> costCalculateService({
  required dynamic packId,
  required dynamic weightId,
  required dynamic cod,
  required dynamic item,
  required dynamic service,
}) async {
  final url = "${MerchantNetwork.rootUrl}api/merchant/delivery-charge/calculate";
  log(url);

  final bodyData = {
    "packageid": packId.toString(),
    "weight": weightId.toString(),
    "service": service.toString(),
    "item": item.toString(),
    "cod": cod.toString(),
  };


  final response = await http.post(
    Uri.parse(url),
    body: bodyData,
    headers: {
      'api_token': SecureStore.apiToken,
    },
  );

  if (response.statusCode == 200) {
    final Map<String, dynamic> responseData = json.decode(response.body);
    log("Response delivery: ${responseData['delivery_charge']}");
    return ChargeCalculateModel.fromJson(responseData);
  } else {
    throw Exception('Failed to calculate delivery charge');
  }
}

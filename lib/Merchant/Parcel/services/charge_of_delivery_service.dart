
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../Network/MerchantNetwork.dart';
import '../models/charge_of_delivery_model.dart';

class ChargeOfDeliveryService {
  final String endpoint = "api/charge/get/1";
  final String rootUrl = MerchantNetwork.rootUrl;

  Future<ChargeOfDeliveryModel?> fetchChargeOfDelivery() async {
    final String fullUrl = '$rootUrl$endpoint';
    try {
      final response = await http.get(Uri.parse(fullUrl));

      if (response.statusCode == 200) {
        // Assuming the API returns a single ChargeOfDeliveryModel as JSON
        final List<ChargeOfDeliveryModel> charges =
        chargeOfDeliveryModelFromJson(response.body);
        return charges.isNotEmpty ? charges.first : null;
      } else {
        // Optionally, you can throw an exception or log the error
        if (kDebugMode) {
          print('Error fetching charge: ${response.statusCode}');
        }
        return null;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Exception occurred: $e');
      }
      return null;
    }
  }
}

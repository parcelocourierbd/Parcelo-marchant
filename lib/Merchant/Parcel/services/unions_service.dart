import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../Network/MerchantNetwork.dart';
import '../models/unions_model.dart';

class UnionsService {
  /// Fetch unions by area ID
  Future<UnionsModel?> fetchUnions({required int areaId}) async {
    final String fullUrl = "${MerchantNetwork.rootUrl}api/merchant/get_union/$areaId";

    try {
      final response = await http.get(Uri.parse(fullUrl));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return unionsModelFromJson(response.body);
        } else {
          if (kDebugMode) {
            print("API returned success = false");
          }
          return null;
        }
      } else {
        if (kDebugMode) {
          print("Failed to fetch unions. Status code: ${response.statusCode}");
        }
        return null;
      }
    } catch (e) {
      if (kDebugMode) {
        print("Exception occurred while fetching unions: $e");
      }
      return null;
    }
  }
}

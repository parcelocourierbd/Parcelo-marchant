import 'dart:convert';
import 'dart:developer';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../../Network/MerchantNetwork.dart';
import '../model/track_model.dart';

class TrackParcelService {
  Future<TrackModel> getData(String trackId) async {
    final _ = GetStorage();
    try {
      final response = await http.get(
        Uri.parse("${MerchantNetwork.rootUrl}api/parcel/track/$trackId"),
        // headers: {
        //   'id': "155",
        // },
      );

      if (response.statusCode == 200) {
        log("Response body: ${response.body}");
        final data = jsonDecode(response.body);
        if (data['trackInfos'] != null) {
          log("Parcel details data: ${response.body}");
          return trackModelFromJson(response.body); // non-nullable return
        } else {
          log("No track info found in response.");
          throw Exception("No track info found for parcel ID: $trackId");
        }
      } else {
        log("Failed to fetch parcel: ${response.statusCode}");
        throw Exception("Failed to fetch parcel: ${response.statusCode}");
      }
    } catch (e) {
      log("Exception occurred while fetching parcel: $e");
      throw Exception("Error fetching parcel data: $e");
    }
  }
}

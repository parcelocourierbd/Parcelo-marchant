import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../../Models/ParcelModel.dart';
import '../../Network/MerchantNetwork.dart';
import '../Parcel/models/quick_tech_all_district_response.dart';
import '../Parcel/models/quick_tech_banks_data_response.dart';
import '../controller/quick_tech_registration_controller.dart';

class QuickTechParcelController extends GetxController {
  // Filters
  var selectedFilterValue = 'all'.obs;
  var selectedFromDate = Rxn<DateTime>();
  var selectedToDate = Rxn<DateTime>();

  final registrationController = Get.put(QuickTechRegistrationController());

  // Pick Date
  Future<void> pickDate(BuildContext context, {bool ?isFromDate}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isFromDate == true
          ? selectedFromDate.value ?? DateTime.now()
          : selectedToDate.value ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      if (isFromDate== true) {
        selectedFromDate.value = picked;
      } else {
        selectedToDate.value = picked;
      }
    }
  }

  // Banks
  var bankListData = <QuickTechBanksDataResponse>[].obs;
  var selectBank = 'Select'.obs;
  RxInt selectedBankId = 0.obs;

  RxBool isLoading = false.obs;

  Future<void> getBankData() async {
    try {
      isLoading.value = true;
      final uri = Uri.parse('${MerchantNetwork.rootUrl}api/bankList');
      final request = http.MultipartRequest('GET', uri);
      final response = await request.send();
      isLoading.value = false;

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final List<dynamic> jsonData = json.decode(responseBody);
        bankListData.value =
            jsonData.map((item) => QuickTechBanksDataResponse.fromJson(item)).toList();
        debugPrint('Bank List Count: ${bankListData.length}');
      } else {
        debugPrint('Bank API Error: ${response.reasonPhrase}');
      }
    } catch (e) {
      isLoading.value = false;
      debugPrint('Bank API Exception: $e');
    }
  }

  // Districts & Areas
  var allDistrictData = <QuickTechAllDistrictResponse>[].obs;
  var selectDistrict = 'Select'.obs;
  var selectArea = 'Select'.obs;

  RxInt selectedDistrictId = 0.obs;
  RxInt selectedAreaId = 0.obs;

  Future<void> getAllDistrict() async {
    try {
      isLoading.value = true;
      final uri = Uri.parse('${MerchantNetwork.rootUrl}api/merchant/district_list');
      final request = http.MultipartRequest('GET', uri);
      final response = await request.send();
      isLoading.value = false;

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final List<dynamic> jsonData = json.decode(responseBody);
        allDistrictData.value =
            jsonData.map((item) => QuickTechAllDistrictResponse.fromJson(item)).toList();
        debugPrint('District Count: ${allDistrictData.length}');
      } else {
        debugPrint('District API Error: ${response.reasonPhrase}');
      }
    } catch (e) {
      isLoading.value = false;
      debugPrint('District API Exception: $e');
    }
  }

  // Preferences
  final pref = GetStorage();

  // Parcels Dashboard
  var dashboardParcelTypeData = <Parcels>[].obs;

  Future<void> getDashboardParcel({
    String? statusId,
    String? filterType,
    String? startDate,
    String? endDate,
  }) async {

      final userId = pref.read('storageUser')?.toString() ?? '';
      final headers = {
        'id': userId,
        'status': statusId ?? '',
      };

      final uri = Uri.parse(
        '${MerchantNetwork.rootUrl}api/merchant/parcels-status'
            '?startdate=${startDate ?? ''}'
            '&enddate=${endDate ?? ''}'
            '&filter=${filterType ?? 'all'}',
      );
    debugPrint('Dashboard Parcel :: $uri');
    debugPrint('Dashboard headers :: $headers');
      final request = http.MultipartRequest('GET', uri);
      request.headers.addAll(headers);

      final response = await request.send();

      if (response.statusCode == 200) {
        final jsonString = await response.stream.bytesToString();
        final jsonData = json.decode(jsonString);
        final data = ParcelModel.fromJson(jsonData);
        dashboardParcelTypeData.value = data.parcels ?? [];

        debugPrint('Dashboard Parcel Count: ${dashboardParcelTypeData.length}');
      } else {
        debugPrint('Dashboard Parcel API Error: ${response.reasonPhrase}');
      }
  }
}

import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:percelo_merchant/Network/MerchantNetwork.dart';
import '../../../Dialog/MyDialog.dart';
import 'balance_model.dart';

class BalanceController extends GetxController {
  var isLoading = false.obs;
  var balance = BalanceModel().obs;
  final box = GetStorage();

  @override
  void onInit() {
    getMerchantBalance();
    super.onInit();
  }

  Future<void> getMerchantBalance() async {
    var url = Uri.parse('${MerchantNetwork.rootUrl}api/merchant/balance');
    var headers = {'id': box.read("storageUser").toString()};
    debugPrint('Testing :: $url  ${box.read("storageUser").toString()}');

      isLoading.value = true;
      final response = await http.get(url, headers: headers);
      isLoading.value = false;
      if (response.statusCode == 200) {
        if (kDebugMode) {
          print('Response: ${response.body}');
        }
        var data = jsonDecode(response.body);
        balance.value = BalanceModel.fromJson(data);
        if (kDebugMode) {
          print('Decoded JSON::: $data');
        }
      } else {
        if (kDebugMode) {
          print('Request failed with status: ${response.statusCode}');
        }
      }
      balance.refresh();
  }

  Future<void> sendPaymentRequest({
    required String paymentMethod,
    required String description,
    required String amount,
    required String note,
    required List<int> parcelId,
    required BuildContext context,
  }) async {
    try {
      isLoading.value = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      var headers = {
        'id': box.read("storageUser").toString(),
        'Content-Type': 'application/json',
      };

      Map<String, dynamic> body = {
        "payment_method": paymentMethod,
        "amount": int.tryParse(amount) ?? 0,
        "parcel_id": parcelId,
        "description": description,
        "note": note,
      };

      print(jsonEncode(body));

      // Use http.Request instead of http.post
      var request = http.Request(
        'POST',
        Uri.parse('${MerchantNetwork.rootUrl}api/merchant/payment/request'),
      );

      request.headers.addAll(headers);
      request.body = jsonEncode(body);

      var streamedResponse = await request.send();
      var responseBody = await streamedResponse.stream.bytesToString();
      var jsonResponse = jsonDecode(responseBody);

      Navigator.of(context, rootNavigator: true).pop(); // Close loading

      print(jsonResponse);

      if (streamedResponse.statusCode == 200) {
        if (jsonResponse['success'] == true) {
          await getMerchantBalance();

          CustomDialog(
            context,
            title: 'Success',
            body:
                jsonResponse['message'] ?? 'Payment request sent successfully',
            isOkButton: true,
            okButtonText: 'OK',
          ).show();
        } else {
          CustomDialog(
            context,
            title: 'Failed',
            body: jsonResponse['message'] ?? 'Failed to send payment request',
            isOkButton: true,
            okButtonText: 'OK',
          ).show();
        }
      } else {
        CustomDialog(
          context,
          title: 'Error',
          body: 'Request failed with status: ${streamedResponse.statusCode}',
          isOkButton: true,
          okButtonText: 'OK',
        ).show();
      }
    } catch (e) {
      Navigator.of(context, rootNavigator: true).pop(); // Close loading
      if (kDebugMode) print('Error sending payment request: $e');

      CustomDialog(
        context,
        title: 'Error',
        body: 'Something went wrong. Please try again.',
        isOkButton: true,
        okButtonText: 'OK',
      ).show();
    } finally {
      isLoading.value = false;
    }
  }
}

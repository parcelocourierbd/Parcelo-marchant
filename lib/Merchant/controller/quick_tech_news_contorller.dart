import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:percelo_merchant/Models/quick_tech_customer_info_model.dart';
import 'package:percelo_merchant/Models/quick_tech_news_model.dart';
import 'package:http/http.dart' as http;
import 'package:percelo_merchant/Network/MerchantNetwork.dart';

class QuickTechNewsController extends GetxController{
  var newsData = QuickTechNewsModel().obs;
  RxBool isLoading = RxBool(false);
  Future<void> getNewsData()async{
    var request = http.Request('GET', Uri.parse('${MerchantNetwork.rootUrl}api/notice'));
    isLoading.value = true;
    http.StreamedResponse response = await request.send();
   isLoading.value = false;
    if (response.statusCode == 200) {
      String responseBody = await response.stream.bytesToString();
      var jsonData = jsonDecode(responseBody);

      newsData.value = QuickTechNewsModel.fromJson(jsonData);
      debugPrint("Data stored successfully in News Data");
    }
    else {
      if (kDebugMode) {
        print(response.reasonPhrase);
      }
    }
  }

  var customerInfoData = QuickTechCustomerInfoModel().obs;
  Future<void> getCustomerData({required String number})async{
    var request = http.Request('GET', Uri.parse('${MerchantNetwork.rootUrl}api/customer/history?phonenumber=$number'));
    isLoading.value = true;
    http.StreamedResponse response = await request.send();
    isLoading.value = false;
    if (response.statusCode == 200) {
      String responseBody = await response.stream.bytesToString();
      var jsonData = jsonDecode(responseBody);

      customerInfoData.value = QuickTechCustomerInfoModel.fromJson(jsonData);
      debugPrint("Data stored successfully in CustomerData");
    }
    else {
      if (kDebugMode) {
        print(response.reasonPhrase);
      }
    }
  }
}
import 'package:percelo_merchant/core/notif_read.dart';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:percelo_merchant/Dialog/LoadingDialog.dart';
import 'package:percelo_merchant/core/secure_store.dart';
import 'package:percelo_merchant/Dialog/MyDialog.dart';
import 'package:percelo_merchant/GlobalUtils/UI_Colors.dart';
import 'package:percelo_merchant/Merchant/controller/quick_tech_registration_controller.dart';
import 'package:percelo_merchant/Models/CodChargeModel.dart';
import 'package:percelo_merchant/Models/DeliverymanModel.dart';
import 'package:percelo_merchant/Models/MerchantAuthModel.dart';
import 'package:percelo_merchant/Models/MerchantDashboardModel.dart';
import 'package:percelo_merchant/Models/NearestZoneModel.dart';
import 'package:percelo_merchant/Models/ParcelDetailModel.dart';
import 'package:percelo_merchant/Models/ParcelTrackModel.dart';
import 'package:percelo_merchant/Models/ParcelTypeModel.dart';
import 'package:percelo_merchant/Models/PaymentModel.dart';
import 'package:percelo_merchant/Models/PickupModel.dart';
import 'package:percelo_merchant/Models/ServicesModel.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:percelo_merchant/Models/quick_tech_notification_model.dart';

import '../Models/MerchantModel.dart';
import '../Models/ParcelModel.dart';

class MerchantNetwork {

  Future<List<String>> fetchSliderImages() async {
    try {
      final response = await GetConnect().get('${rootUrl}api/merchant/slider');
      if (response.statusCode == 200 && response.body != null && response.body['success'] == true) {
        final sliders = response.body['sliders'] as List<dynamic>;
        return sliders.map<String>((slider) =>
          '${rootUrl}' + (slider['image'] ?? '')
        ).toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }
 static String rootUrl = 'https://parcelobd.com/';
final controller = Get.put(QuickTechRegistrationController());
  final pref = GetStorage();
final registrationController = Get.put(QuickTechRegistrationController());
  getParcelType() async {


    var response = await http.get(Uri.parse("${rootUrl}api/parcelType"));
    var jsonData = json.decode(response.body);

    List<ParcelTypeModel> types = jsonData.map<ParcelTypeModel>((json) {
      return ParcelTypeModel.fromJson(json);
    }).toList();

    for (int i = 0; i < types.length; i++) {
      pref.write(types[i].id.toString(), types[i].title);
    }
  }
 Future<void> anotherlogin(String phoneNumber, String password, bool fromStart) async {
   Loading.show();
   final box = GetStorage();

   try {
     final Map<String, String> data = {
       'phoneNumber': phoneNumber,
       'password': password,
     };

     final response = await http.post(
       Uri.parse("${MerchantNetwork.rootUrl}api/merchant/login"),
       body: data,
     );


     final Map<String, dynamic> jsonData = json.decode(response.body);
     final responseData = MerchantAuthModel.fromJson(jsonData);

     Loading.dismiss();

     if (responseData.success == true) {
       log("===================login data$responseData");

       // Save user data to storage
       pref.write('userTypeNew', responseData.data?.userType ?? "Merchant");
       pref.write('userId', responseData.data?.id ?? '');
       pref.write('storageUser', responseData.data?.id ?? '');
       pref.write('userName', responseData.data?.firstName ?? '');
       pref.write('companyName', responseData.data?.companyName ?? '');
       pref.write('userPhone', responseData.data?.phoneNumber ?? '');
       pref.write('userType', "Merchant");

       await SecureStore.setApiToken((jsonData['data']['api_token'] ?? '').toString());

       debugPrint('Login User Id :: ${pref.read("storageUser")}');

       Get.offAndToNamed('/merchant/home');
     } else {
       // Handle login failure
       if (responseData.wrongPassword == true) {
         CustomDialog(
           Get.context!,
           title: 'Failed',
           body: responseData.message ?? "Wrong password",
           isOkButton: true,
           okButtonText: "Retry",
           okButtonClick: () => Get.back(),
         ).show();
       } else if (responseData.verified == false) {
         CustomDialog(
           Get.context!,
           title: 'Failed',
           body: responseData.message ?? "Account not verified",
           isOkButton: true,
           okButtonText: "Ok",
           okButtonClick: () => verifyOtpForLogin(phoneNumber),
         ).show();
       } else {
         CustomDialog(
           Get.context!,
           title: 'Failed',
           body: responseData.message ?? "Login failed",
           isOkButton: true,
           okButtonText: "Ok",
           okButtonClick: () => Get.back(),
         ).show();
       }
     }
   } catch (e, stackTrace) {
     Loading.dismiss();
     log("Error during login: $e");
     log(stackTrace.toString());

     CustomDialog(
       Get.context!,
       title: 'Error',
       body: "Something went wrong. Please try again.",
       isOkButton: true,
       okButtonText: "Ok",
       okButtonClick: () => Get.back(),
     ).show();
   }
 }

 Future<void> anotherregister({
   required String businessName,
   required String name,
   required String phoneNumber,
   required String email,
   required String divisionId,
   required String districtId,
   required String areaId,
   required String password,
   required String userType,
 }) async {
   try {
     Loading.show();
     log("User type: $userType");

     final Map<String, String> data = {
       'companyName': businessName,
       'firstName': name,
       'phoneNumber': phoneNumber,
       'emailAddress': email,
       'division_id': divisionId,
       'district_id': districtId,
       'area_id': areaId,
       'agree': "1",
       'password': password,
       'userType': userType,
     };

     log("Request data: $data");

     final response = await http.post(
       Uri.parse("${MerchantNetwork.rootUrl}api/merchant/register"),
       body: data,
     );

     log("Response status: ${response.statusCode}");
     final Map<String, dynamic> jsonData = json.decode(response.body);

     final responseData = MerchantAuthModel.fromJson(jsonData);

     Loading.dismiss();
     log("Response data: $jsonData");

     if (responseData.success==true) {
       CustomDialog(
         Get.context!,
         title: 'Success',
         body: "Register Success",
         isOkButton: true,
         okButtonText: "Ok",
         okButtonClick: () {
           Get.toNamed('/merchant/otp/$phoneNumber', parameters: {
             'phoneNumber': phoneNumber,
           });
         },
       ).show();
     } else {
       CustomDialog(
         Get.context!,
         title: 'Failed',
         body: jsonData["message"] ?? "Registration failed",
         isOkButton: true,
         okButtonText: "Retry",
         okButtonClick: () => Get.back(),
       ).show();
     }
   } catch (e, stacktrace) {
     Loading.dismiss();
     log("Error during registration: $e");
     log(stacktrace.toString());
     CustomDialog(
       Get.context!,
       title: 'Error',
       body: 'Something went wrong. Please try again.',
       isOkButton: true,
       okButtonText: 'Ok',
       okButtonClick: () => Get.back(),
     ).show();
   }
 }

  register(String businessName, String name, String phoneNumber, String email,
      String username, String pickLocation, String socialLink) async {
    Loading.show();

    Map<String, dynamic> data = {
      'companyName': businessName,
      'firstName': name,
      'phoneNumber': phoneNumber,
      'emailAddress': email,
      'username': username,
      'pickLocation': pickLocation,
      'socialLink': socialLink,
    };

    var response = await http.post(Uri.parse("${rootUrl}api/merchant/register"),
        body: data, encoding: Encoding.getByName("utf-8"));

   var jsonData = json.decode(response.body);

    MerchantAuthModel responseData =  MerchantAuthModel.fromJson(jsonData);

    Loading.dismiss();
    CustomDialog(Get.context!,
        title: responseData.success  == true? 'Success' : 'Failed',
        body: responseData.message??'',
        isOkButton: true,
        okButtonText: responseData.success == true ? "OK" : "Retry", okButtonClick: () {
      Get.back();
      if (responseData.success == true) {
        Get.back();
      }
    }).show();
  }

 Future<void> anotherRegister({
   required String businessName,
   required String name,
   required String phoneNumber,
   required String email,
   required String divisionId,
   required String districtId,
   required String areaId,
   required String password,
   required String userType,
 }) async {
   try {
     Loading.show();
     log("User type: $userType");

     // Prepare request data
     final Map<String, String> data = {
       'companyName': businessName,
       'firstName': name,
       'phoneNumber': phoneNumber,
       'emailAddress': email,
       'division_id': divisionId,
       'district_id': districtId,
       'area_id': areaId,
       'agree': '1',
       'password': password,
       'userType': userType,
     };

     log("Request data: $data");

     // Make POST request
     final response = await http.post(
       Uri.parse('$rootUrl/api/merchant/register'),
       body: data,
     );

     log("Response status: ${response.statusCode}");
     log("Response body: ${response.body}");

     // Parse JSON response
     final Map<String, dynamic> jsonData = json.decode(response.body);
     final MerchantAuthModel responseData = MerchantAuthModel.fromJson(jsonData);

     Loading.dismiss();

     if (responseData.success == true) {
       CustomDialog(
         Get.context!,
         title: 'Success',
         body: "Registration successful!",
         isOkButton: true,
         okButtonText: "Ok",
         okButtonClick: () {
           Get.toNamed('/merchant/otp/$phoneNumber', parameters: {
             'phoneNumber': phoneNumber,
           });
         },
       ).show();
     } else {
       CustomDialog(
         Get.context!,
         title: 'Failed',
         body: jsonData["message"] ?? "Registration failed",
         isOkButton: true,
         okButtonText: "Retry",
         okButtonClick: () {
           Get.back();
         },
       ).show();
     }
   } catch (e, stacktrace) {
     Loading.dismiss();
     log("Error during registration: $e");
     log(stacktrace.toString());

     CustomDialog(
       Get.context!,
       title: 'Error',
       body: "Something went wrong. Please try again.",
       isOkButton: true,
       okButtonText: "Ok",
       okButtonClick: () => Get.back(),
     ).show();
   }
 }

 Future<bool> login(String phoneNumber) async {
   try {
     Loading.show();

     final Map<String, String> data = {'phoneNumber': phoneNumber};
     final response =
     await http.post(Uri.parse('$rootUrl/api/merchant/login'), body: data);

     final Map<String, dynamic> jsonData = json.decode(response.body);
     log(jsonData.toString());

     Loading.dismiss();

     if (jsonData['success'] == true) {
       Get.snackbar("Code Sent", jsonData['message'] ?? "OTP sent successfully");
       return true;
     } else {
       return false;
     }
   } catch (e, stacktrace) {
     Loading.dismiss();
     log("Login error: $e");
     log(stacktrace.toString());
     Get.snackbar("Error", "Something went wrong during login");
     return false;
   }
 }

 Future<void> anotherLogin(String phoneNumber, String password, bool fromStart) async {
   try {
     Loading.show();
     final _ = GetStorage();

     final Map<String, String> data = {
       'phoneNumber': phoneNumber,
       'password': password,
     };

     final response =
     await http.post(Uri.parse('$rootUrl/api/merchant/login'), body: data);
     log("Login response: ${response.body}");

     final Map<String, dynamic> jsonData = json.decode(response.body);
     final MerchantAuthModel responseData = MerchantAuthModel.fromJson(jsonData);

     if (responseData.success == true) {
       log("===================login data: $responseData");

       // Save data in GetStorage and shared preferences
       pref.write('userTypeNew', responseData.data?.userType ?? '');
       pref.write('userId', responseData.data?.id ?? 0);
       pref.write('storageUser', responseData.data?.id ?? 0);
       pref.write('userName', responseData.data?.firstName ?? '');
       pref.write('companyName', responseData.data?.companyName ?? '');
       pref.write('userPhone', responseData.data?.phoneNumber ?? '');
       pref.write('userType', "Merchant");

    //   box.write('api_token', responseData.data?. ?? '');
       Get.offAndToNamed('/merchant/home');
     } else {
       // Handle different error cases
       if (responseData.wrongPassword == true) {
         CustomDialog(
           Get.context!,
           title: 'Failed',
           body: responseData.message ?? "Wrong password",
           isOkButton: true,
           okButtonText: "Retry",
           okButtonClick: () => Get.back(),
         ).show();
       } else if (responseData.verified == false) {
         CustomDialog(
           Get.context!,
           title: 'Failed',
           body: responseData.message ?? "User not verified",
           isOkButton: true,
           okButtonText: "Ok",
           okButtonClick: () => verifyOtpForLogin(phoneNumber),
         ).show();
       } else {
         CustomDialog(
           Get.context!,
           title: 'Failed',
           body: responseData.message ?? "Login failed",
           isOkButton: true,
           okButtonText: "Ok",
           okButtonClick: () => Get.back(),
         ).show();
       }
     }
   } catch (e, stacktrace) {
     Loading.dismiss();
     log("anotherLogin error: $e");
     log(stacktrace.toString());
     Get.snackbar("Error", "Something went wrong during login");
   } finally {
     Loading.dismiss();
   }
 }

 Future<void> verifyOtpForLogin(String phoneNumber) async {
   try {
     Loading.show();
     final Map<String, String> data = {"phoneNumber": phoneNumber};
     log("Sending OTP request: $data");

     final response = await http.post(
       Uri.parse('$rootUrl/api/merchant/resendotp'),
       body: data,
     );

     log("OTP response: ${response.body}");
     Loading.dismiss();

     final Map<String, dynamic> jsonData = json.decode(response.body);

     if (response.statusCode == 200 && jsonData['success'] == true) {
       Get.toNamed('/merchant/otp/$phoneNumber', parameters: {'phoneNumber': phoneNumber});
     } else {
       Get.snackbar("Error", "Couldn't send OTP code right now");
     }
   } catch (e, stacktrace) {
     Loading.dismiss();
     log("verifyOtpForLogin error: $e");
     log(stacktrace.toString());
     Get.snackbar("Error", "Couldn't send OTP code right now");
   }
 }

  verifyOTP(String phoneNumber, String verifyToken) async {
    Loading.show();

    var data = {
      'phoneNumber': phoneNumber,
      'verifyToken': verifyToken,
    };
    log(data.toString());

    var response = await http.post(
      Uri.parse("${rootUrl}api/merchant/otpverify"),
      body: data,
    );

   var jsonData = json.decode(response.body);
    log(response.body.toString());

    MerchantAuthModel responseData =  MerchantAuthModel.fromJson(jsonData);

    if (responseData.success == true) {
      Loading.dismiss();

      pref.write('userId', responseData.data?.id);
      pref.write('userName', responseData.data?.firstName);
      pref.write('userPhone', responseData.data?.phoneNumber);
      pref.write('userType', "Merchant");
      Get.offAllNamed('/merchant/login');
      debugPrint('User Id check ::${responseData.data?.id}');
    } else {
      Loading.dismiss();
      CustomDialog(Get.context!,
          title: 'Failed',
          body: responseData.message??'',
          isOkButton: true,
          okButtonText: "Retry", okButtonClick: () {
        Get.back();
      }).show();
    }
  }

  logout() async {
    Loading.show();
    await pref.erase();
    await SecureStore.clear();
    Get.offAllNamed('/merchant/login');
    Loading.dismiss();
  }

  passwordReset(String phone) async {
    Loading.show();

    Map<String, dynamic> data = {'phoneNumber': phone};

    var response = await http.post(
        Uri.parse("${rootUrl}api/merchant/password/reset"),
        headers: {'Accept': 'application/json'},
        body: data,
        encoding: Encoding.getByName("utf-8"));

    var jsonData = json.decode(response.body);

    if (jsonData['success']) {
      Loading.dismiss();
      CustomDialog(Get.context!,
          title: 'Success',
          body: jsonData['message'],
          isOkButton: true,
          okButtonText: "Ok", okButtonClick: () {
        Get.toNamed('/merchant/password/verify/${jsonData['resetCustomerId']}');
      }).show();
    } else {
      Loading.dismiss();
      CustomDialog(Get.context!,
          title: 'Failed',
          body: jsonData['message'],
          isOkButton: true,
          okButtonText: "Retry", okButtonClick: () {
        Get.back();
      }).show();
    }
  }

  passwordVerify(String id, String verifyPin, String newPassword) async {
    Loading.show();

    Map<String, dynamic> data = {
      'verifyPin': verifyPin,
      'newPassword': newPassword,
    };

    var response = await http.post(
        Uri.parse("${rootUrl}api/merchant/password/verify"),
        headers: {'id': id, 'Accept': 'application/json'},
        body: data,
        encoding: Encoding.getByName("utf-8"));

    var jsonData = json.decode(response.body);

    if (jsonData['success']) {
      Loading.dismiss();
      CustomDialog(Get.context!,
          title: 'Success',
          body: jsonData['message'],
          isOkButton: true,
          okButtonText: "Ok", okButtonClick: () {
        Get.offAndToNamed('/root');
      }).show();
    } else {
      Loading.dismiss();
      CustomDialog(Get.context!,
          title: 'Failed',
          body: jsonData['message'],
          isOkButton: true,
          okButtonText: "Retry", okButtonClick: () {
        Get.back();
      }).show();
    }
  }

 Future<MerchantDashboardModel?> getMerchantDashboardData({
   String? type,
   String? startDate,
   String? endDate,
 }) async {
   try {
     final String userId = pref.read('storageUser')?.toString() ?? '';
     debugPrint('User Id For Dashboard: $userId');

     final Uri url = Uri.parse(
       '$rootUrl'
           'api/merchant/dashboard/report'
           '?startdate=${startDate ?? ''}'
           '&enddate=${endDate ?? ''}'
           '&filter=${type ?? ''}',
     );

     debugPrint('Request URL: $url');

     final response = await http.get(
       url,
       headers: {'id': userId},
     );

     if (response.statusCode == 200) {
       final Map<String, dynamic> jsonData = json.decode(response.body);
       debugPrint('dashboard data ::: $jsonData');
       return MerchantDashboardModel.fromJson(jsonData);
     } else {
       debugPrint('Failed to fetch dashboard data. Status code: ${response.statusCode}');
       return null;
     }
   } catch (e, stacktrace) {
     debugPrint('Error fetching dashboard data: $e');
     debugPrint(stacktrace.toString());
     return null;
   }
 }

  Future<MerchantModel> getUserData() async {

    var response = await http.get(Uri.parse("${rootUrl}api/merchant/profile"), headers: {'id': pref.read('storageUser').toString()});
    log("${rootUrl}api/merchant/profile");
   // log('Splash Data check ::: ${response.body}');
    log('Splash User Id check ::: ${pref.read('storageUser').toString()}');
  var  jsonData = json.decode(response.body);
    MerchantModel model = MerchantModel.fromJson(jsonData['profileinfos']);

    pref.write('userId', model.id);
    pref.write('userName', model.firstName);
    pref.write('userPhone', model.phoneNumber);
    debugPrint('User Id ::: ${pref.read('storageUser').toString()}');
   debugPrint('User Type ::: ${model.firstName}');
    return model;
  }

 Future<QuickTechNotificationModel?> getNotificationData() async {
   final pref = GetStorage();
   try {
     final response = await http.get(
       Uri.parse("${rootUrl}api/notification-count"),
       headers: {
         'id': pref.read('storageUser').toString(),
       },
     );

     log("🔗 URL: ${rootUrl}api/notification-count");
     log("📦 Response Body: ${response.body}");
     log("👤 Storage User ID: ${pref.read('storageUser').toString()}");

     if (response.statusCode == 200) {
       final jsonData = json.decode(response.body);

       QuickTechNotificationModel model =
       QuickTechNotificationModel.fromJson(jsonData);

       // Optional: store some useful info
       NotifRead.sync(model);

       debugPrint('✅ Notification Count: ${model.totalCount}');
       debugPrint('✅ Success: ${model.success}');
       return model;
     } else {
       log("❌ Error: ${response.statusCode}");
       return null;
     }
   } catch (e, s) {
     log("❌ Exception: $e");
     log("🧾 StackTrace: $s");
     return null;
   }
 }


  Future<List<NearestZoneModel>> getNearestZones() async {
    var response = await http.get(Uri.parse("${rootUrl}api/nearestZone"));
  var  jsonData = json.decode(response.body);

    List<NearestZoneModel> zones = jsonData.map<NearestZoneModel>((json) {
      return NearestZoneModel.fromJson(json);
    }).toList();

    return zones;
  }

 Future<bool> updateUserData({
   String? phoneNumber,
   String? pickLocation,
   String? pickupArea,
   String? pickupPreference,
   String? paymentMethod,
   String? withdrawal,
   String? nameOfBank,
   String? bankBranch,
   String? bankAcHolder,
   String? bankAcNo,
   String? routingNumber,
   String? bkashNumber,
   String? rocketNumber,
   String? nogodNumber,
   String? pickupDistrict,
   required BuildContext context,
 }) async {
   Loading.show();

   try {
     final url = Uri.parse('${MerchantNetwork.rootUrl}api/merchant/profile/update');
     final request = http.MultipartRequest('POST', url);

     final userId = pref.read('storageUser')?.toString() ?? '';
     request.fields['id'] = userId;

     // Helper to add only non-empty fields
     void addIfNotEmpty(String key, String? value) {
       if (value != null && value.trim().isNotEmpty) {
         request.fields[key] = value.trim();
       }
     }

     addIfNotEmpty('phoneNumber', phoneNumber);
     addIfNotEmpty('pickLocation', pickLocation);
     addIfNotEmpty('pickuparea', pickupArea);
     addIfNotEmpty('pickupPreference', pickupPreference);
     addIfNotEmpty('paymentMethod', paymentMethod);
     addIfNotEmpty('withdrawal', withdrawal);
     addIfNotEmpty('nameOfBank', nameOfBank);
     addIfNotEmpty('bankBranch', bankBranch);
     addIfNotEmpty('bankAcHolder', bankAcHolder);
     addIfNotEmpty('bankAcNo', bankAcNo);
     addIfNotEmpty('routingNumber', routingNumber);
     addIfNotEmpty('bkashNumber', bkashNumber);
     addIfNotEmpty('rocketNumber', rocketNumber);
     addIfNotEmpty('nogodNumber', nogodNumber);
     addIfNotEmpty('pickupDistrict', pickupDistrict);

     request.headers.addAll({'Accept': 'application/json'});

     debugPrint('Request Fields: ${request.fields}');

     final streamedResponse = await request.send();
     Loading.dismiss();
     final response = await http.Response.fromStream(streamedResponse);

     final Map<String, dynamic> jsonData = json.decode(response.body);
     debugPrint('Response: $jsonData');

     Loading.dismiss();

     final success = jsonData['success'] == true;

     // Show result dialog directly using CustomDialog's show method
     CustomDialog(
       context,
       title: success ? 'Success' : 'Failed',
       body: jsonData['message'] ??
           (success ? 'Profile updated successfully.' : 'Failed to update profile.'),
       isOkButton: true,
       okButtonText: success ? 'Ok' : 'Retry',
       okButtonClick: (){
         Loading.dismiss();
         Get.back();
         Get.back();
       },
     ).show();

     return success;
   } catch (e, stacktrace) {
     Loading.dismiss(); // Ensure loading is dismissed on error

     debugPrint('Error updating user data: $e');
     debugPrint(stacktrace.toString());

     // Show error dialog directly
     CustomDialog(
       context,
       title: 'Error',
       body: 'Something went wrong. Please try again.',
       isOkButton: true,
       okButtonText: 'Ok',
       okButtonClick: () {
         Loading.dismiss();
         Get.back();
         Get.back();
       }
     ).show();

     return false;
   }
 }


 Future<List<ServicesModel>> getServices() async {

    var response = await http.get(Uri.parse("${rootUrl}api/services/choose"));
   var jsonData = json.decode(response.body);
    // log(jsonData.toString());

    List<ServicesModel> services = jsonData.map<ServicesModel>((json) {
      return ServicesModel.fromJson(json);
    }).toList();

    return services;
  }

  Future<ServicesModel> getService(String slug) async {

    var response = await http
        .get(Uri.parse("${rootUrl}api/service"), headers: {'slug': slug});
   var jsonData = json.decode(response.body);

    return ServicesModel.fromJson(jsonData);
  }

  Future<CodChargeModel> getCodCharge() async {

    var response = await http.get(Uri.parse("${rootUrl}api/cod/get"));
   var jsonData = json.decode(response.body);

    return CodChargeModel.fromJson(jsonData);
  }

  createParcel(
      // String name,
      // String phoneNumber,
      // String address,
      // String invoiceNo,
      // String weight,
      // int parcelType,
      // String cod,
      // String productPrice,
      // int receiveZone,
      // String note,
      // int deliveryCharge,
      // int extraDeliveryCharge,
      // int codCharge,
      // int orderType,
      // int codType, {
      // int divisionId,
      // int districtId,
      // }
      ) async {
    Loading.show();

    // Map data = {
    //   'name': name,
    //   'recipientPhone': phoneNumber,
    //   'recipientAddress': address,
    //   'invoiceNo': invoiceNo,
    //   'productWeight': weight,
    //   'percelType': parcelType,
    //   'cod': cod,
    //   'sale_price': productPrice,
    //   'note': note,
    //   'deliveryCharge': deliveryCharge.toString(),
    //   'extraDeliveryCharge': extraDeliveryCharge.toString(),
    //   'package': orderType.toString(),
    //   'codType': codType.toString(),
    //   'area_id': receiveZone.toString(),
    //   'division_id': divisionId.toString(),
    //   'district_id': districtId.toString(),
    // };
    var data = {
      "cod": "1000",
      "sale_price": "3500",
      "invoice_id": null,
      "percelType": "1",
      "recipientName": "Alif",
      "recipientAddress": "Haragach",
      "recipientPhone": "01770900477",
      "productWeight": 1,
      "note": null,
      "deliveryCharge": 60,
      "extraDeliveryCharge": 20,
      "division_id": "15",
      "district_id": "63",
      "area_id": "290",
      "package": "4"
    };
    if (kDebugMode) {
      print(data.toString());
    }

    var response = await http.post(
      Uri.parse("${rootUrl}api/merchant/parcel/create"),
      headers: {
        'id': pref.read('storageUser').toString(),
      },
      body: data,
      // encoding: Encoding.getByName("utf-8"),
    );
    log(response.body.toString());

   var jsonData = json.decode(response.body);

    Loading.dismiss();
    log(jsonData.toString());

    CustomDialog(Get.context!,
        title: 'Message',
        body: jsonData['message'],
        isOkButton: true,
        okButtonText: "OK", okButtonClick: () {
      Get.back();
      // Get.back();
    }).show();
  }

  createPickupRequest(int pickuptype, int area, String pickupAddress,
      String note, String estimedparcel) async {
    Loading.show();

    Map<String, dynamic> data = {
      'pickuptype': json.encode(pickuptype),
      'area': json.encode(area),
      'pickupAddress': pickupAddress,
      'note': note,
      'estimedparcel': estimedparcel,
    };

    var response = await http.post(
        Uri.parse("${rootUrl}api/merchant/pickup/request"),
        headers: {
          'id': pref.read('storageUser').toString(),
          'Accept': 'application/json'
        },
        body: data,
        encoding: Encoding.getByName("utf-8"));

   var jsonData = json.decode(response.body);

    Loading.dismiss();

    CustomDialog(Get.context!,
        title: 'Message',
        body: jsonData['message'],
        isOkButton: true,
        okButtonText: "OK", okButtonClick: () {
      Get.back();
      Get.back();
    }).show();
  }

 Future<bool> createRedBugParcel({
   String? cod,
   String? selfPrice,
   String? name,
   String? parcelType,
   String? recipientName,
   String? address,
   String? phone,
   String? parcelWeight,
   String? note,
   String? lot,
   dynamic item,
   dynamic service,
   int? extraDeliveryCharge,
   String? divisionId,
   String? districtId,
   String? areaId,
   String? package,
 }) async {
   Loading.show();

   try {
     final box = GetStorage();
     final String apiToken = SecureStore.apiToken;

     final Map<String, dynamic> data = {
       "cod": cod ?? '',
       "invoice_id": selfPrice ?? '',
       "recipientName": recipientName ?? '',
       "recipientAddress": address ?? '',
       "recipientPhone": phone ?? '',
       "lot": lot ?? '',
       "note": note ?? '',
       "district_id": districtId,
       "area_id": areaId ?? '',
       "weight": parcelWeight ?? '',
       "package": package ?? '',
       "item": item ?? {},
       "service": service ?? {},
       "extraDeliveryCharge": extraDeliveryCharge ?? 0,
     };

     if (districtId == null || districtId == 'null') {
       data.remove('district_id');
     }
     if(areaId == null || areaId == 'null'){
       data.remove('area_id');
     }

     final response = await http.post(
       Uri.parse("${rootUrl}api/merchant/api-parcel/create"),
       headers: {
         'Content-Type': 'application/json',
         'api_token': apiToken,
       },
       body: jsonEncode(data),
     );

     Loading.dismiss();

     if (response.statusCode == 200) {
       final responseBody = jsonDecode(response.body);
       final trackingCode = responseBody['data']?['trackingCode'] ?? '';
       final message = responseBody['message'] ?? 'Parcel created successfully.';

       CustomDialog(
         Get.context!,
         title: 'Message',
         bodyWidget: Column(
           crossAxisAlignment: CrossAxisAlignment.start,
           mainAxisSize: MainAxisSize.min, // important for Column in dialog
           children: [
             Text(
               message,
               style: TextStyle(fontSize: 16),
             ),
             const SizedBox(height: 10),
             if (trackingCode.isNotEmpty)
               Row(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                   Flexible(
                     child: Text(
                       'Tracking Id: $trackingCode',
                       style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                     ),
                   ),
                   IconButton(
                     icon: Icon(Icons.copy, color: UIColors.primaryColor),
                     onPressed: () {
                       Clipboard.setData(ClipboardData(text: trackingCode));
                       Get.snackbar(
                         'Copied',
                         'Tracking Id copied to clipboard',
                         snackPosition: SnackPosition.BOTTOM,
                       );
                     },
                   ),
                 ],
               ),
           ],
         ),
         isOkButton: true,
         okButtonText: "OK",
         okButtonClick: () {
           Loading.dismiss();
           Get.back();
           Get.back();
         },
       ).show();
       return true;
     }

     else {
       Loading.dismiss();
       throw Exception(
         'Failed to create parcel: ${response.statusCode} ${response.body}',
       );
     }
   } catch (e, stacktrace) {
     Loading.dismiss();
     debugPrint('Error creating parcel: $e');
     debugPrint(stacktrace.toString());

     CustomDialog(
       Get.context!,
       title: 'Error',
       body: 'Something went wrong. Please try again.',
       isOkButton: true,
       okButtonText: 'OK',
       okButtonClick: () {
         Loading.dismiss();
         Get.back();
       }
     ).show();
     return false;
   }
 }


  Future<List<PickupModel>> getPickups(int startFrom) async {

    var response = await http
        .get(Uri.parse("${rootUrl}api/merchant/pickup/$startFrom"), headers: {
      'id': pref.read('storageUser').toString(),
      'Accept': 'application/json'
    });

   var jsonData = json.decode(response.body);

    List<PickupModel> pickups = jsonData.map<PickupModel>((json) {
      return PickupModel.fromJson(json);
    }).toList();

    log(pickups.length.toString());
    return pickups;
  }

  Future<DeliverymanModel> getDeliveryMen(int id) async {

    var response = await http.get(Uri.parse("${rootUrl}api/deliveryman/$id"));

   var jsonData = json.decode(response.body);

    return DeliverymanModel.fromJson(jsonData);
  }

  Future<List<Parcels>> getParcels(int startFrom) async {

    log("get parcel Url ::   ${rootUrl}api/merchant/parcels/$startFrom");
    var response = await http
        .get(Uri.parse("${rootUrl}api/merchant/parcels/$startFrom"), headers: {
      'id': pref.read('storageUser').toString(),
      'Accept': 'application/json'
    });
   var jsonData = json.decode(response.body);
    if (kDebugMode) {
      print(jsonData.toString());
    }

    List<Parcels> parcels = jsonData['parcels'].map<Parcels>((json) {
      return Parcels.fromJson(json);
    }).toList();

    return parcels;
  }

  Future<ParcelDetailModel> getParcelDetails(String parcelTrackingCode) async {


    log('Percel tracking code : $parcelTrackingCode');
    var response = await http.get(
        Uri.parse(
          "${rootUrl}api/parcel/track/$parcelTrackingCode",
          // rootUrl + "api/merchant/parcel/$parcelId",
        ),
        headers: {
          'id': pref.read('storageUser').toString(),
          'Accept': 'application/json'
        });
    // log(response.body);

  var  jsonData = json.decode(response.body);

    return ParcelDetailModel.fromJson(jsonData['parcel']);
  }

  Future<ServicesModel> getServiceById(int id) async {

    var response = await http.get(Uri.parse(
      "${rootUrl}api/service/$id}",
    ));
 var   jsonData = json.decode(response.body);

    return ServicesModel.fromJson(jsonData);
  }

 Future<void> updateParcel({
   required String id,
   String? note,
   String? phoneNumber,
 }) async {
   Loading.show();

   try {
     final url = Uri.parse("${rootUrl}api/merchant/parcelnoteupdate");

     Map<String, dynamic> data = {
       "parcel_id": id,
       "note": note ?? '',
       "recipientPhone":phoneNumber??''
     };

     debugPrint('Update Parcel Request Data: $data');

     final response = await http.post(
       url,
       headers: {
         'id': pref.read('storageUser').toString(),
         'Accept': 'application/json',
       },
       body: data,
       encoding: Encoding.getByName("utf-8"),
     );

     final Map<String, dynamic> jsonData = json.decode(response.body);
     debugPrint('Update Parcel Response: $jsonData');

     Loading.dismiss();

     CustomDialog(
       Get.context!,
       title: 'Message',
       body: jsonData['message'] ?? 'Parcel updated successfully',
       isOkButton: true,
       okButtonText: "OK",
       okButtonClick: () {
         Get.back(); // close dialog
         Get.back(); // go back to previous screen
       },
     ).show();
   } catch (e, stacktrace) {
     Loading.dismiss();
     debugPrint('Error updating parcel: $e');
     debugPrint(stacktrace.toString());

     CustomDialog(
       Get.context!,
       title: 'Error',
       body: 'Something went wrong. Please try again.',
       isOkButton: true,
       okButtonText: 'OK',
       okButtonClick: () => Get.back(),
     ).show();
   }
 }

  Future<List<PaymentModel>> getPayments(int startFrom) async {
    log(pref.read("userId").toString());

    var response = await http
        .get(Uri.parse("${rootUrl}api/merchant/payments/$startFrom"), headers: {
      'id': pref.read('storageUser').toString(),
      'Accept': 'application/json'
    });
   var jsonData = json.decode(response.body);
    if (kDebugMode) {
      print(jsonData.toString());
    }

    List<PaymentModel> payments = jsonData.map<PaymentModel>((json) {
      return PaymentModel.fromJson(json);
    }).toList();

    return payments;
  }

 Future<List<Parcels>> getParcelPayments(String id) async {
   try {
     var response = await http.get(Uri.parse("${rootUrl}api/merchant/parcel/payments/$id"));

     if (response.statusCode == 200) {
       var jsonData = json.decode(response.body);
       debugPrint('Issue check :: $jsonData');

       List<Parcels> payments;

       // Check if the response is a List (direct array of parcels)
       if (jsonData is List) {
         payments = jsonData.map<Parcels>((json) {
           return Parcels.fromJson(json);
         }).toList();
       }
       // If it's a Map with 'parcels' key (for backward compatibility)
       else if (jsonData is Map && jsonData.containsKey('parcels')) {
         payments = (jsonData['parcels'] as List).map<Parcels>((json) {
           return Parcels.fromJson(json);
         }).toList();
       }
       else {
         debugPrint('Unexpected response format: $jsonData');
         return [];
       }

       return payments;
     } else {
       debugPrint('HTTP Error: ${response.statusCode}');
       throw Exception('Failed to load parcel payments: ${response.statusCode}');
     }
   } catch (e) {
     debugPrint('Error in getParcelPayments: $e');
     rethrow;
   }
 }

  Future<ParcelTrackModel> getParcelNotes(trackId) async {

    if (kDebugMode) {
      print("${rootUrl}api/parcel/track/$trackId");
    }
    var response =
        await http.get(Uri.parse("${rootUrl}api/parcel/track/$trackId"));
    var jsonData = json.decode(response.body);
    // log(jsonData.)
    return ParcelTrackModel.fromJson(jsonData);
  }

  support(String subject, String description) async {
    Loading.show();

    Map<String, dynamic> data = {
      'subject': subject,
      'description': description
    };

    var response = await http.post(Uri.parse("${rootUrl}api/merchant/support"),
        headers: {
          'id': pref.read('storageUser').toString(),
          'Accept': 'application/json'
        },
        body: data,
        encoding: Encoding.getByName("utf-8"));

  var  jsonData = json.decode(response.body);

    Loading.dismiss();

    CustomDialog(Get.context!,
        title: 'Message',
        body: jsonData['message'],
        isOkButton: true,
        okButtonText: "Ok", okButtonClick: () {
      Get.back();
    }).show();
  }
  
}

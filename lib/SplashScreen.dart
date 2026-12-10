/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com;
Description: QuickTech IT maintain standard quality for Website and Creative Design
*/

import 'dart:async';

import 'package:percelo_merchant/Merchant/controller/quick_tech_registration_controller.dart';
import 'package:percelo_merchant/Network/MerchantNetwork.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

// ignore: camel_case_types
class QuickTechIT_SplashScreen extends StatefulWidget {
  const QuickTechIT_SplashScreen({super.key});

  @override
  QuickTechIT_SplashScreenState createState() =>
      QuickTechIT_SplashScreenState();
}

// ignore: camel_case_types
class QuickTechIT_SplashScreenState extends State<QuickTechIT_SplashScreen> {
   late Timer timer;
  double opacity = 0.0;

  final pref = GetStorage();
final controller = Get.put(QuickTechRegistrationController());
  @override
  void initState() {
    super.initState();

    MerchantNetwork().getParcelType();

    timer = Timer.periodic(Duration(seconds: 1), (Timer t) {
      if (opacity != 1.0) {
        setState(() {
          opacity += 0.5;
        });
      }
    });

     Future.delayed(const Duration(seconds: 3), () {
      var storageId = pref.read('storageUser');

      if (storageId != null && int.tryParse(storageId.toString()) != null) {

      } else {
        debugPrint('Invalid or null storageUser: $storageId');
        Get.offAllNamed('/merchant/login');
        return;
      }

      final userType = pref.read('userType')?.toString();
      if (userType == "Merchant") {
        MerchantNetwork()
            .getUserData()
            .then((value) => Get.offAllNamed('/merchant/home'));
      } else {
        Get.offAllNamed('/merchant/login');
      }
        });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: AnimatedOpacity(
          opacity: opacity,
          duration: const Duration(seconds: 1),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Image(image: AssetImage('assets/images/logobg.png'), width: 240, fit: BoxFit.contain),
            const SizedBox(height: 28),
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 3, color: Color(0xFF068D69)),
            ),
          ]),
        ),
      ),
    );
  }
}

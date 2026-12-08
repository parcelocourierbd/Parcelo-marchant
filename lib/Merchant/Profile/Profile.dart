/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com;
Description: QuickTech IT maintain standard quality for Website and Creative Design
*/

import 'package:flutter/services.dart';
import 'package:percelo_merchant/GlobalUtils/Decoration.dart';
import 'package:percelo_merchant/GlobalUtils/UI_Colors.dart';
import 'package:percelo_merchant/Merchant/Utils/MerchantBottomBar.dart';
import 'package:percelo_merchant/Models/MerchantModel.dart';
import 'package:percelo_merchant/Network/MerchantNetwork.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../responsive_flutter.dart';
import '../Utils/quick_tech_exit_dialog.dart';

class QuickTechIT_Profile extends StatefulWidget {
  const QuickTechIT_Profile({super.key});

  @override
  QuickTechIT_ProfileState createState() => QuickTechIT_ProfileState();
}

class QuickTechIT_ProfileState extends State<QuickTechIT_Profile> {
  MerchantModel? userData; // Make it nullable

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    MerchantModel value = await MerchantNetwork().getUserData();
    setState(() {
      userData = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (userData == null) {
      // Show loader while fetching data
      return Scaffold(
        backgroundColor: UIColors.pageBackground,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        bool shouldExit = await QuickTechExitDialog.show(context);
        if (shouldExit) {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        extendBody: true,
        appBar: AppBar(
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
          elevation: 0,
          backgroundColor: UIColors.primaryColor,
          iconTheme: const IconThemeData(color: Colors.black),
          automaticallyImplyLeading: false,
          title: const Text(
            "Profile",
            style: TextStyle(color: Colors.white),
          ),
        ),
        backgroundColor: UIColors.pageBackground,
        bottomNavigationBar: MerchantBottomBar(),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Container(
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.5)),
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Align(
                        alignment: Alignment.center,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(200),
                            child: const SizedBox(
                              height: 100,
                              width: 100,
                              child: Icon(
                                Icons.person,
                                size: 100,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      if (userData!.companyName != null &&
                          userData!.companyName!.isNotEmpty) ...[
                        Text(
                          "Company Name",
                          style: TextStyle(
                            fontSize:
                            ResponsiveFlutter.of(context).fontSize(1.8),
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          userData!.companyName!,
                          style: TextStyle(
                            fontSize:
                            ResponsiveFlutter.of(context).fontSize(2.2),
                            color: UIColors.blackColor,
                          ),
                        ),
                        const SizedBox(height: 15),
                      ],
                      Text(
                        "Owner's Name",
                        style: TextStyle(
                          fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        (userData!.firstName ?? "") + " (id: ${userData?.id})",
                        style: TextStyle(
                          fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
                          color: UIColors.blackColor,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        'Phone',
                        style: TextStyle(
                          fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        userData!.phoneNumber != null
                            ? "0${userData!.phoneNumber}"
                            : "",
                        style: TextStyle(
                          fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
                          color: UIColors.blackColor,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        'Email',
                        style: TextStyle(
                          fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        userData!.emailAddress ?? "",
                        style: TextStyle(
                          fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
                          color: UIColors.blackColor,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        'Office Address',
                        style: TextStyle(
                          fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        userData!.pickLocation ?? "",
                        style: TextStyle(
                          fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
                          color: UIColors.blackColor,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Container(
                        width: MediaQuery.of(context).size.width,
                        decoration: CustomDecoration().buttonDecoration(),
                        child: TextButton(
                          style: ButtonStyle(
                            padding: WidgetStateProperty.all(
                                const EdgeInsets.all(8.0)),
                          ),
                          onPressed: () {
                            Get.toNamed('/merchant/settings');
                          },
                          child: Text(
                            'Edit',
                            style: TextStyle(
                              fontSize:
                              ResponsiveFlutter.of(context).fontSize(2.2),
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: MediaQuery.of(context).size.width,
                        decoration: CustomDecoration().buttonDecoration(),
                        child: TextButton(
                          style: ButtonStyle(
                            padding: WidgetStateProperty.all(
                                const EdgeInsets.all(8.0)),
                          ),
                          onPressed: () {
                            MerchantNetwork().logout();
                          },
                          child: Text(
                            'Log out',
                            style: TextStyle(
                              fontSize:
                              ResponsiveFlutter.of(context).fontSize(2.2),
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 70),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com;
Description: QuickTech IT maintain standard quality for Website and Creative Design
*/

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:percelo_merchant/Merchant/Parcel/track_parcel_notes_view.dart';
import '../../GlobalUtils/Decoration.dart';
import '../../GlobalUtils/UI_Colors.dart';
import '../../responsive_flutter.dart';
import '../Utils/MerchantBottomBar.dart';

// ignore: camel_case_types
class QuickTechIT_TrackParcel extends StatefulWidget {
  const QuickTechIT_TrackParcel({super.key});

  @override
  QuickTechIT_TrackParcelState createState() =>
      QuickTechIT_TrackParcelState();
}

// ignore: camel_case_types
class QuickTechIT_TrackParcelState extends State<QuickTechIT_TrackParcel> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  TextEditingController idController =  TextEditingController();

  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: MerchantBottomBar(),
      appBar: AppBar(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
        elevation: 0,
        leading: GestureDetector(
            onTap: (){
              Get.back();
            },
            child: Icon(Icons.arrow_back,color: Colors.white,)),
        backgroundColor: UIColors.primaryColor,
        iconTheme: IconThemeData(color: Colors.white),
        automaticallyImplyLeading: false,
        // leading: IconButton(
        //   icon: Icon(Icons.arrow_back, color: Colors.white),
        //   onPressed: () => Get.back(),
        // ),
        title: Text(
          "Track parcels",
          style: TextStyle(color: Colors.white),
        ),
      ),
      backgroundColor: UIColors.pageBackground,
      //endDrawer: NavigationDrawer(),
      body: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                Lottie.asset("assets/images/Tracking my package (1).json"),

                SizedBox(
                    width: Get.width,
                    child: Text('Track Parcel',
                        style: TextStyle(
                            fontSize:
                                ResponsiveFlutter.of(context).fontSize(2),
                            color: UIColors.blackColor),
                        textAlign: TextAlign.left)),
                SizedBox(
                  height: 5,
                ),
                Container(
                  decoration: CustomDecoration().textFieldDecoration(),
                  child: TextFormField(
                    controller: idController,
                    // keyboardType: TextInputType.number,
                    // validator: (value) =>
                    //     value == "" ? 'Please enter Track Number' : null,
                    // inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                      border: InputBorder.none,
                      hintStyle:
                          TextStyle(color: Colors.grey.withValues(alpha: 0.8)),
                      hintText: 'Enter Your Track Number',
                    ),
                  ),
                ),
                SizedBox(
                  height: 50,
                ),
                Container(
                  width: Get.width,
                  decoration: CustomDecoration().buttonDecoration(),
                  child: TextButton(
                    style: ButtonStyle(
                        padding:
                            WidgetStateProperty.all(EdgeInsets.all(8.0))),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        // Get.toNamed(
                        //     '/merchant/parcel/track/${idController.text}');
                        Get.to(TrackParcelDetailsView(
                          trackParcelId: idController.text,
                        ));
                      }
                    },
                    child: Text(
                      'search',
                      style: TextStyle(
                          fontSize:
                              ResponsiveFlutter.of(context).fontSize(2.2),
                          color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          )),
    );
  }
}

/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com
Description: QuickTech IT maintains standard quality for Website and Creative Design
*/

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../GlobalUtils/Decoration.dart';
import '../../GlobalUtils/UI_Colors.dart';
import '../../Network/MerchantNetwork.dart';
import '../../responsive_flutter.dart';

class QuickTechIT_MerchantForgetPassword extends StatefulWidget {
  const QuickTechIT_MerchantForgetPassword({super.key});

  @override
  State<QuickTechIT_MerchantForgetPassword> createState() =>
      _QuickTechIT_MerchantForgetPasswordState();
}

class _QuickTechIT_MerchantForgetPasswordState
    extends State<QuickTechIT_MerchantForgetPassword> {
  final TextEditingController phoneController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  void _onSubmit() {
    if (_formKey.currentState!.validate()) {
      MerchantNetwork().passwordReset(phoneController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UIColors.pageBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FractionallySizedBox(
                widthFactor: 0.7,
                child: Image.network(
                  "https://image.freepik.com/free-vector/forgot-password-concept-illustration_114360-1010.jpg",
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: Get.width,
                child: Text(
                  "Forget Password",
                  style: TextStyle(
                    color: UIColors.blackColor,
                    fontSize: ResponsiveFlutter.of(context).fontSize(4),
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 30),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    SizedBox(
                      width: Get.width,
                      child: Text(
                        "Phone",
                        style: TextStyle(
                          color: UIColors.blackColor,
                          fontSize: ResponsiveFlutter.of(context).fontSize(2),
                        ),
                        textAlign: TextAlign.left,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      decoration: CustomDecoration().textFieldDecoration(),
                      child: TextFormField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (phone) {
                          if (phone == null || phone.isEmpty) {
                            return "Please provide your phone number";
                          } else if (phone.length != 11) {
                            return "Phone number must be 11 digits";
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          contentPadding:
                          const EdgeInsets.fromLTRB(20, 15, 20, 15),
                          prefixIcon: Icon(
                            Icons.phone_iphone,
                            color: UIColors.primaryColor,
                          ),
                          border: InputBorder.none,
                          hintStyle: TextStyle(
                            color: Colors.grey.withValues(alpha: 0.8),
                          ),
                          hintText: "Phone",
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Container(
                      width: Get.width,
                      decoration: CustomDecoration().buttonDecoration(),
                      child: TextButton(
                        style: ButtonStyle(
                          padding: WidgetStateProperty.all(
                            const EdgeInsets.all(8.0),
                          ),
                        ),
                        onPressed: _onSubmit,
                        child: Text(
                          "Submit",
                          style: TextStyle(
                            fontSize:
                            ResponsiveFlutter.of(context).fontSize(2.2),
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

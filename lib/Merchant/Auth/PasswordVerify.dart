/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com
Description: QuickTech IT maintains standard quality for Website and Creative Design
*/

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../GlobalUtils/UI_Colors.dart';
import '../../Network/MerchantNetwork.dart';
import '../../responsive_flutter.dart';

class QuickTechItMerchantPasswordVerify extends StatefulWidget {
  const QuickTechItMerchantPasswordVerify({super.key});

  @override
  State<QuickTechItMerchantPasswordVerify> createState() =>
      _QuickTechItMerchantPasswordVerifyState();
}

class _QuickTechItMerchantPasswordVerifyState
    extends State<QuickTechItMerchantPasswordVerify> {
  late final String id = Get.parameters['id'] ?? '';

  final TextEditingController pinController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UIColors.pageBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: Get.width,
                  child: Text(
                    "Verify",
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
                      /// Verify Pin
                      SizedBox(
                        width: Get.width,
                        child: Text(
                          'Verify Pin',
                          style: TextStyle(
                            color: UIColors.blackColor,
                            fontSize:
                            ResponsiveFlutter.of(context).fontSize(2),
                          ),
                          textAlign: TextAlign.left,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withAlpha(128),
                              blurRadius: 4,
                              offset: const Offset(4, 4),
                            ),
                          ],
                        ),
                        child: TextFormField(
                          controller: pinController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Please enter verify pin";
                            }
                            return null;
                          },
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.fromLTRB(20, 0, 20, 0),
                            border: InputBorder.none,
                            hintText: "Verify Pin",
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      /// New Password
                      SizedBox(
                        width: Get.width,
                        child: Text(
                          'New Password',
                          style: TextStyle(
                            color: UIColors.blackColor,
                            fontSize:
                            ResponsiveFlutter.of(context).fontSize(2),
                          ),
                          textAlign: TextAlign.left,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withAlpha(128),
                              blurRadius: 4,
                              offset: const Offset(4, 4),
                            ),
                          ],
                        ),
                        child: TextFormField(
                          controller: passwordController,
                          obscureText: true,
                          keyboardType: TextInputType.visiblePassword,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Please enter your new password";
                            } else if (value.length < 8) {
                              return "Password must be at least 8 characters";
                            }
                            return null;
                          },
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.fromLTRB(20, 0, 20, 0),
                            border: InputBorder.none,
                            hintText: "New Password",
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      /// Submit Button
                      Container(
                        width: Get.width,
                        decoration: BoxDecoration(
                          color: UIColors.primaryColor,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withAlpha(128),
                              blurRadius: 4,
                              offset: const Offset(4, 4),
                            ),
                          ],
                        ),
                        child: TextButton(
                          style: ButtonStyle(
                            padding: WidgetStateProperty.all(
                              const EdgeInsets.all(8.0),
                            ),
                          ),
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              MerchantNetwork().passwordVerify(
                                id,
                                pinController.text.trim(),
                                passwordController.text.trim(),
                              );
                            }
                          },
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
      ),
    );
  }
}

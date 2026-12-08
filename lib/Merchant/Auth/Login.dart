/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com
Description: QuickTech IT maintains standard quality for Website and Creative Design
*/

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:percelo_merchant/Merchant/controller/quick_tech_registration_controller.dart';

import '../../GlobalUtils/Decoration.dart';
import '../../GlobalUtils/UI_Colors.dart';
import '../../Network/MerchantNetwork.dart';
import '../../responsive_flutter.dart';
import '../Utils/quick_tech_exit_dialog.dart';

class QuickTechItMerchantLogin extends StatefulWidget {
  const QuickTechItMerchantLogin({super.key});

  @override
  State<QuickTechItMerchantLogin> createState() => _QuickTechItMerchantLoginState();
}

class _QuickTechItMerchantLoginState extends State<QuickTechItMerchantLogin> {
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
 final registerController = Get.put(QuickTechRegistrationController());
  @override
  Widget build(BuildContext context) {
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
        backgroundColor: UIColors.pageBackground,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  FractionallySizedBox(
                    widthFactor: 0.7,
                    child: SizedBox(
                      width: Get.width,
                      child: const Image(
                        image: AssetImage('assets/images/logobg.png'),
                        width: 70,
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Merchant Login",
                    style: TextStyle(
                      color: UIColors.blackColor,
                      fontSize: ResponsiveFlutter.of(context).fontSize(3),
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  /// --- FORM START ---
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Container(
                          decoration: CustomDecoration().textFieldDecoration(),
                          child: TextFormField(
                            controller: phoneController,
                            validator: (phone) {
                              if (phone == null || phone.isEmpty) {
                                return "Please enter your phone number";
                              } else if (phone.length != 11) {
                                return "Phone number must be 11 digits";
                              }
                              return null;
                            },
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
                              prefixIcon: Icon(Icons.phone_iphone, color: UIColors.primaryColor),
                              border: InputBorder.none,
                              hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8)),
                              hintText: "Mobile Number",
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        Container(
                          decoration: CustomDecoration().textFieldDecoration(),
                          child: Obx(()=>TextFormField(
                            obscureText:registerController.isShowPassword.value,
                            controller: passwordController,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please enter your password";
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
                              border: InputBorder.none,
                              prefixIcon: Icon(Icons.lock_rounded, color: UIColors.primaryColor),

                              suffixIcon: GestureDetector(
                                  onTap: (){
                                    registerController.isShowPassword.value = !registerController.isShowPassword.value;
                                  },
                                  child: Icon(registerController.isShowPassword.value? Icons.visibility:Icons.visibility_off)),

                              hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8)),
                              hintText: "Password",
                            ),
                          )),
                        ),
                        const SizedBox(height: 10),

                        InkWell(
                          onTap: () => Get.toNamed('/merchant/password/reset'),
                          child: SizedBox(
                            width: Get.width,
                            child: Text(
                              "Forget Password",
                              style: TextStyle(
                                fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
                                color: UIColors.primaryColor,
                              ),
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ),
                        const SizedBox(height: 50),

                        /// --- LOGIN BUTTON ---
                        Container(
                          width: Get.width,
                          decoration: BoxDecoration(
                            color:  UIColors.primaryColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TextButton(
                            style: ButtonStyle(
                              padding: WidgetStateProperty.all(const EdgeInsets.all(8.0)),
                            ),
                            onPressed: () {
                              if (_formKey.currentState?.validate() ?? false) {
                                MerchantNetwork().anotherlogin(
                                  phoneController.text,
                                  passwordController.text,
                                  false,
                                );
                              }
                            },
                            child: Text(
                              "Login",
                              style: TextStyle(
                                fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        /// --- SIGNUP LINK ---
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "No Account?",
                              style: TextStyle(
                                fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
                                color: UIColors.blackColor,
                              ),
                            ),
                            const SizedBox(width: 10),
                            InkWell(
                              onTap: () => Get.toNamed('/merchant/reg'),
                              child: Text(
                                "Sign Up",
                                style: TextStyle(
                                  fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
                                  color: const Color.fromRGBO(230, 103, 0, 1),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com
Description: QuickTech IT maintains standard quality for Website and Creative Design
*/

import 'package:flutter/material.dart';
import '../../design/app_theme.dart';
import '../../design/auth_shell.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:percelo_merchant/Merchant/controller/quick_tech_registration_controller.dart';

import '../../Network/MerchantNetwork.dart';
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
        if (shouldExit) SystemNavigator.pop();
      },
      child: AuthShell(
        title: 'Merchant login',
        subtitle: 'Sign in to manage your parcels and payments',
        children: [
          Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextFormField(
                controller: phoneController,
                validator: (phone) {
                  if (phone == null || phone.isEmpty) return 'Please enter your phone number';
                  if (phone.length != 11) return 'Phone number must be 11 digits';
                  return null;
                },
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.phone_iphone),
                  hintText: 'Mobile number',
                ),
              ),
              const SizedBox(height: 14),
              Obx(() => TextFormField(
                    obscureText: registerController.isShowPassword.value,
                    controller: passwordController,
                    validator: (v) => (v == null || v.isEmpty) ? 'Please enter your password' : null,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_outline),
                      hintText: 'Password',
                      suffixIcon: IconButton(
                        onPressed: () => registerController.isShowPassword.value =
                            !registerController.isShowPassword.value,
                        icon: Icon(registerController.isShowPassword.value
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined),
                      ),
                    ),
                  )),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Get.toNamed('/merchant/password/reset'),
                  child: const Text('Forgot password?'),
                ),
              ),
              const SizedBox(height: 6),
              AuthButton('Login', onPressed: () {
                if (_formKey.currentState?.validate() ?? false) {
                  MerchantNetwork().anotherlogin(phoneController.text, passwordController.text, false);
                }
              }),
              const SizedBox(height: 14),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('No account?', style: TextStyle(color: AppTokens.textMuted)),
                TextButton(
                  onPressed: () => Get.toNamed('/merchant/reg'),
                  child: const Text('Sign up', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ]),
            ]),
          ),
        ],
      ),
    );
  }
}

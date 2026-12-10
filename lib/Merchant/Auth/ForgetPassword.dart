/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com
Description: QuickTech IT maintains standard quality for Website and Creative Design
*/

import 'package:flutter/material.dart';
import '../../design/auth_shell.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../Network/MerchantNetwork.dart';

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
    return AuthShell(
      title: 'Forgot password',
      subtitle: 'Enter your phone number and we will send a verification code',
      showBack: true,
      children: [
        Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextFormField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (phone) {
                if (phone == null || phone.isEmpty) return 'Please provide your phone number';
                if (phone.length != 11) return 'Phone number must be 11 digits';
                return null;
              },
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.phone_iphone),
                hintText: 'Mobile number',
              ),
            ),
            const SizedBox(height: 20),
            AuthButton('Send code', onPressed: _onSubmit),
          ]),
        ),
      ],
    );
  }
}

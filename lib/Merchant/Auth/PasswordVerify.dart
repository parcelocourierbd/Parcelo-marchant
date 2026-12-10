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
    return AuthShell(
      title: 'Set a new password',
      subtitle: 'Enter the code we sent you and choose a new password',
      showBack: true,
      children: [
        Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextFormField(
              controller: pinController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) => (v == null || v.isEmpty) ? 'Please enter verify pin' : null,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.pin_outlined),
                hintText: 'Verification code',
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: passwordController,
              obscureText: true,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Please enter your new password';
                if (v.length < 8) return 'Password must be at least 8 characters';
                return null;
              },
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.lock_outline),
                hintText: 'New password',
              ),
            ),
            const SizedBox(height: 20),
            AuthButton('Submit', onPressed: () {
              if (_formKey.currentState!.validate()) {
                MerchantNetwork().passwordVerify(
                    id, pinController.text.trim(), passwordController.text.trim());
              }
            }),
          ]),
        ),
      ],
    );
  }
}

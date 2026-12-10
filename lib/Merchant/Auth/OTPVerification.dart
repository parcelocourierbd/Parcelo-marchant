
import 'package:flutter/material.dart';
import '../../design/app_theme.dart';
import '../../design/auth_shell.dart';
import 'package:flutter_countdown_timer/current_remaining_time.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';
import '../../Network/MerchantNetwork.dart';

class QuicktechItMerchantOtpVerification extends StatefulWidget {
  const QuicktechItMerchantOtpVerification({super.key});

  @override
  State<QuicktechItMerchantOtpVerification> createState() =>
      _QuicktechItMerchantOtpVerificationState();
}

class _QuicktechItMerchantOtpVerificationState
    extends State<QuicktechItMerchantOtpVerification> {
  late final String phoneNumber = Get.parameters['phoneNumber'] ?? '';

  final TextEditingController pinController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  int? endTime;

  final defaultPinTheme = PinTheme(
    width: 50,
    height: 56,
    textStyle: const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppTokens.border),
    ),
  );


  Future<void> _codeSent() async {
    final success = await MerchantNetwork().login(phoneNumber);
    if (success) {
      setState(() {
        endTime = DateTime.now().millisecondsSinceEpoch + 1000 * 120;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'OTP verification',
      subtitle: 'A code has been sent to $phoneNumber',
      showBack: true,
      children: [
        Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(
              child: Pinput(
                length: 6,
                controller: pinController,
                defaultPinTheme: defaultPinTheme,
                focusedPinTheme: defaultPinTheme.copyWith(
                  decoration: defaultPinTheme.decoration!.copyWith(
                    border: Border.all(color: AppTokens.primary, width: 2),
                  ),
                ),
                submittedPinTheme: defaultPinTheme,
                validator: (value) => (value == null || value.length != 6) ? 'OTP must be 6 digits' : null,
              ),
            ),
            const SizedBox(height: 20),
            if (endTime != null)
              Center(
                child: CountdownTimer(
                  endTime: endTime!,
                  widgetBuilder: (_, CurrentRemainingTime? time) {
                    if (time == null) {
                      return TextButton(onPressed: _codeSent, child: const Text('Resend code'));
                    }
                    return Text(
                      'Resend in ${time.min ?? 0}:${time.sec?.toString().padLeft(2, '0') ?? '00'}',
                      style: const TextStyle(color: AppTokens.textMuted),
                    );
                  },
                ),
              ),
            const SizedBox(height: 14),
            AuthButton('Login', onPressed: () {
              if (_formKey.currentState!.validate()) {
                MerchantNetwork().verifyOTP(phoneNumber, pinController.text.trim());
              }
            }),
          ]),
        ),
      ],
    );
  }
}

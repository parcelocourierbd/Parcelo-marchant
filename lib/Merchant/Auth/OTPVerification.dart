
import 'package:flutter/material.dart';
import 'package:flutter_countdown_timer/current_remaining_time.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';
import '../../GlobalUtils/Decoration.dart';
import '../../GlobalUtils/UI_Colors.dart';
import '../../Network/MerchantNetwork.dart';
import '../../responsive_flutter.dart';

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
      border: Border.all(color: UIColors.primaryColor),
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
    return Scaffold(
      backgroundColor: UIColors.backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Text(
                    "OTP Verification",
                    style: TextStyle(
                      color: UIColors.blackColor,
                      fontSize: ResponsiveFlutter.of(context).fontSize(4),
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "A code has been sent to\n$phoneNumber",
                    style: TextStyle(
                      fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  /// ✅ Modern Pinput field
                  Pinput(
                    length: 6,
                    controller: pinController,
                    defaultPinTheme: defaultPinTheme,
                    focusedPinTheme: defaultPinTheme.copyWith(
                      decoration: defaultPinTheme.decoration!.copyWith(
                        border: Border.all(color: UIColors.primaryColor, width: 2),
                      ),
                    ),
                    submittedPinTheme: defaultPinTheme,
                    validator: (value) {
                      if (value == null || value.length != 6) {
                        return 'OTP must be 6 digits';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 40),
                  Text(
                    "I didn’t receive a code",
                    style: TextStyle(
                      fontSize: ResponsiveFlutter.of(context).fontSize(2),
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (endTime != null)
                    CountdownTimer(
                      endTime: endTime!,
                      widgetBuilder: (_, CurrentRemainingTime? time) {
                        if (time == null) {
                          return TextButton(
                            onPressed: _codeSent,
                            child: Text(
                              "Resend Code",
                              style: TextStyle(
                                fontSize: ResponsiveFlutter.of(context).fontSize(2),
                                fontWeight: FontWeight.bold,
                                color: UIColors.primaryColor,
                              ),
                            ),
                          );
                        }
                        return Text(
                          '${time.min ?? 0}:${time.sec?.toString().padLeft(2, '0') ?? '00'}',
                          style: TextStyle(
                            fontSize: ResponsiveFlutter.of(context).fontSize(2.5),
                            fontWeight: FontWeight.bold,
                            color: UIColors.primaryColor,
                          ),
                        );
                      },
                    ),

                  const SizedBox(height: 20),

                  /// ✅ Login button
                  Container(
                    width: Get.width,
                    decoration: CustomDecoration().buttonDecoration(),
                    child: TextButton(
                      style: ButtonStyle(
                        padding: WidgetStateProperty.all(const EdgeInsets.all(8.0)),
                      ),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          final code = pinController.text.trim();
                          MerchantNetwork().verifyOTP(phoneNumber, code);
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

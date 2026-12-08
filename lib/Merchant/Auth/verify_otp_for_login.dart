import 'package:flutter/material.dart';
import 'package:flutter_countdown_timer/current_remaining_time.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:get/get.dart';
import 'package:pinput/pinput.dart';

import '../../GlobalUtils/Decoration.dart';
import '../../GlobalUtils/UI_Colors.dart';
import '../../Network/MerchantNetwork.dart';
import '../../responsive_flutter.dart';

class VerifyOtpForLogin extends StatefulWidget {
  const VerifyOtpForLogin({super.key});

  @override
  VerifyOtpForLoginState createState() => VerifyOtpForLoginState();
}

class VerifyOtpForLoginState extends State<VerifyOtpForLogin> {
  String phoneNumber = Get.parameters['phoneNumber'] ?? '';
  final TextEditingController pinController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  int? endTime;

  @override
  void initState() {
    super.initState();
    codeSent();
  }

  void codeSent() async {
    bool sent = await MerchantNetwork().login(phoneNumber);
    if (sent) {
      setState(() {
        endTime = DateTime.now().millisecondsSinceEpoch + 1000 * 120; // 2 min
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 50,
      height: 55,
      textStyle: TextStyle(
          fontSize: 20,
          color: UIColors.blackColor,
          fontWeight: FontWeight.bold),
      decoration: BoxDecoration(
        border: Border.all(color: UIColors.primaryColor),
        borderRadius: BorderRadius.circular(12),
      ),
    );

    return Scaffold(
      backgroundColor: UIColors.backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: BouncingScrollPhysics(),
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
                        fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "A code has been sent \n$phoneNumber",
                    style: TextStyle(
                        fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
                        color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  // PIN Input
                  FractionallySizedBox(
                    widthFactor: 0.7,
                    child: Pinput(
                      length: 6,
                      controller: pinController,
                      defaultPinTheme: defaultPinTheme,
                      validator: (value) {
                        if (value == null || value.length != 6) {
                          return 'OTP must be 6 digits';
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(height: 40),
                  Text(
                    "I didn't get the code",
                    style: TextStyle(
                      fontSize: ResponsiveFlutter.of(context).fontSize(2),
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Countdown / Resend
                  if (endTime != null)
                    CountdownTimer(
                      endTime: endTime!,
                      widgetBuilder: (_, CurrentRemainingTime? time) {
                        if (time == null) {
                          return TextButton(
                            onPressed: codeSent,
                            child: Text(
                              "Resend the code",
                              style: TextStyle(
                                  fontSize: ResponsiveFlutter.of(context)
                                      .fontSize(2),
                                  fontWeight: FontWeight.bold,
                                  color: UIColors.primaryColor),
                            ),
                          );
                        }
                        return Text(
                          '${time.min ?? 0}:${time.sec ?? 0}',
                          style: TextStyle(
                              fontSize:
                              ResponsiveFlutter.of(context).fontSize(2.5),
                              fontWeight: FontWeight.bold,
                              color: UIColors.primaryColor),
                        );
                      },
                    ),

                  const SizedBox(height: 20),

                  // Login Button
                  Container(
                    width: Get.width,
                    decoration: CustomDecoration().buttonDecoration(),
                    child: TextButton(
                      style: ButtonStyle(
                        padding: WidgetStateProperty.all(
                          const EdgeInsets.all(8.0),
                        ),
                      ),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          MerchantNetwork()
                              .verifyOTP(phoneNumber, pinController.text.trim());
                        }
                      },
                      child: Text(
                        "Login",
                        style: TextStyle(
                            fontSize:
                            ResponsiveFlutter.of(context).fontSize(2.2),
                            color: Colors.white),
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

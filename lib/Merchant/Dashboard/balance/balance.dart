import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../GlobalUtils/UI_Colors.dart';
import '../../../GlobalUtils/custom_loader.dart';
import 'balance_controller.dart';
import 'balance_details_page.dart';

class AnimationToShowBalance extends StatefulWidget {
  const AnimationToShowBalance({super.key});

  @override
  AnimationToShowBalanceState createState() => AnimationToShowBalanceState();
}

class AnimationToShowBalanceState extends State<AnimationToShowBalance> {
  final BalanceController balanceController = Get.find<BalanceController>();
  bool isAnimation = false;
  bool _isBalanceShown = false;
  bool _isBalance = true;

  @override
  Widget build(BuildContext context) {
    return Obx(() => balanceController.isLoading.value
        ? CustomLoader(UIColors.primaryColor)
        : SizedBox(
      width: Get.width / 1.5,
      height: 50,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  /// --- BALANCE DETAILS SECTION ---
                  IgnorePointer(
                    ignoring: !_isBalanceShown,
                    child: AnimatedOpacity(
                      opacity: _isBalanceShown ? 1 : 0,
                      duration: const Duration(seconds: 1),
                      child: InkWell(
                        onTap: () {
                          log("Navigating to balance details...");
                          Get.to(() => const BalanceDetails());
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: UIColors.blackColor,
                            ),
                          ),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  const SizedBox(width: 10),
                                  Text(
                                    '৳ ${balanceController.balance.value.merchantdue.toString()}',
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(
                                        left: 16.0,
                                        top: 3,
                                        bottom: 3,
                                        right: 3),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius:
                                        BorderRadius.circular(15),
                                        color: UIColors.primaryColor,
                                      ),
                                      child: const Padding(
                                        padding: EdgeInsets.all(8.0),
                                        child: Text(
                                          "Details",
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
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
                  ),

                  /// --- CHECK BALANCE BUTTON ---
                  IgnorePointer(
                    ignoring: !_isBalance,
                    child: AnimatedOpacity(
                      opacity: _isBalance ? 1 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: GestureDetector(
                        onTap: changeState,
                        child: Center(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: UIColors.primaryColor,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                'Check Balance',
                                style: TextStyle(
                                  color: UIColors.primaryColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ));
  }

  /// Changes state to show and hide balance details with timed animation.
  void changeState() async {
    isAnimation = true;
    _isBalance = false;
    if (mounted) setState(() {});

    // Show balance
    await Future.delayed(
      const Duration(milliseconds: 800),
        () { if (mounted) setState(() => _isBalanceShown = true); });

    // Auto-hide after 30 seconds
    await Future.delayed(
      const Duration(seconds: 30),
        () { if (mounted) setState(() => _isBalanceShown = false); });

    // Reset animation
    await Future.delayed(
      const Duration(milliseconds: 200),
        () { if (mounted) setState(() => isAnimation = false); });

    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      setState(() {
      _isBalance = true;
    });
    }
  }
}

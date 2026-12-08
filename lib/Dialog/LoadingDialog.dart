import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:percelo_merchant/GlobalUtils/UI_Colors.dart';

class Loading {
  static bool _isShowing = false;

  static void show() {
    if (!_isShowing && Get.context != null) {
      _isShowing = true;

      showDialog(
        context: Get.context!,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: Colors.white.withValues(alpha: 229),
            insetPadding: EdgeInsets.symmetric(horizontal: 100),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const SizedBox(height: 15),
                const CircularProgressIndicator(),
                const SizedBox(height: 15),
                Text(
                  "লোড হচ্ছে...",
                  style: TextStyle(
                    color: UIColors.primaryColor,
                    fontSize: 16, // Use a fixed font size or responsive lib
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      );
    }
  }

  /// Dismiss loading dialog
  static void dismiss() {
    if (_isShowing) {
      _isShowing = false;
      if (Get.isDialogOpen ?? false) {
        Get.back(); // Close the dialog
      }
    }
  }
}

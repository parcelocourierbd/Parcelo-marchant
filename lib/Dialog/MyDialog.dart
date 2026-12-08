import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter/services.dart';
import '../GlobalUtils/UI_Colors.dart';
import '../responsive_flutter.dart';

class CustomDialog {
  final BuildContext context;
  final String title;
  final String body;
  final Widget? bodyWidget; // New optional widget
  final bool isOkButton;
  final String okButtonText;
  final VoidCallback okButtonClick;
  final bool isCancelButton;
  final String cancelButtonText;
  final VoidCallback cancelButtonClick;

  CustomDialog(
      this.context, {
        this.title = "Title",
        this.body = "Body shows here",
        this.bodyWidget,
        this.isOkButton = false,
        this.okButtonText = "OK",
        VoidCallback? okButtonClick,
        this.isCancelButton = false,
        this.cancelButtonText = "Cancel",
        VoidCallback? cancelButtonClick,
      })  : okButtonClick = okButtonClick ??
      (() => Navigator.of(context, rootNavigator: true).pop('dialog')),
        cancelButtonClick = cancelButtonClick ??
            (() => Navigator.of(context, rootNavigator: true).pop('dialog'));

  void show() {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) => Dialog(
        backgroundColor: Colors.white.withValues(alpha: 0.9),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // Title
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              color: UIColors.primaryColor,
              child: Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: ResponsiveFlutter.of(context).fontSize(2.5),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            // Success Animation
            Lottie.asset("assets/images/Success.json", repeat: false),
            const SizedBox(height: 5),
            // Body
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: bodyWidget ??
                  Text(
                    body,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
                    ),
                    textAlign: TextAlign.center,
                  ),
            ),
            const SizedBox(height: 20),
            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isCancelButton)
                  Container(
                    height: 35,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: UIColors.primaryColor),
                    ),
                    child: TextButton(
                      style: ButtonStyle(
                        padding: WidgetStateProperty.all(
                          const EdgeInsets.all(5.0),
                        ),
                        overlayColor: WidgetStateProperty.all(
                            Colors.grey.shade200),
                      ),
                      onPressed: cancelButtonClick,
                      child: Text(
                        cancelButtonText,
                        style: TextStyle(
                          fontSize:
                          ResponsiveFlutter.of(context).fontSize(2.0),
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                if (isCancelButton && isOkButton) const SizedBox(width: 5),
                if (isOkButton)
                  Container(
                    height: 35,
                    decoration: BoxDecoration(
                      color: UIColors.primaryColor,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: TextButton(
                      style: ButtonStyle(
                        padding: WidgetStateProperty.all(
                          const EdgeInsets.all(5.0),
                        ),
                      ),
                      onPressed: okButtonClick,
                      child: Text(
                        okButtonText,
                        style: TextStyle(
                          fontSize:
                          ResponsiveFlutter.of(context).fontSize(2.0),
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

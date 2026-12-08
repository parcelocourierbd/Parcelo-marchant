import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../GlobalUtils/UI_Colors.dart';
import '../../../responsive_flutter.dart';

Future<void> customDialogue(BuildContext context) {
  Widget buildOptionCard({
    required String title,
    required String subtitle,
    required String timeText,
    required Color cardColor,
    required VoidCallback onTap,
  }) {
    return TextButton(
      onPressed: onTap,
      child: Column(
        children: [
          const SizedBox(height: 30),
          Stack(
            alignment: Alignment.topCenter,
            children: <Widget>[
              Container(
                width: Get.width,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10.0),
                  color: cardColor,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 50),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: ResponsiveFlutter.of(context).fontSize(3),
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: ResponsiveFlutter.of(context).fontSize(2.5),
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
              FractionalTranslation(
                translation: const Offset(0.0, -0.5),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(200),
                  child: Container(
                    decoration: BoxDecoration(
                      color: UIColors.primaryColor,
                      boxShadow: const [
                        BoxShadow(color: Colors.white, offset: Offset(15.0, 15.0)),
                      ],
                    ),
                    height: 80,
                    width: 80,
                    child: Center(
                      child: Text(
                        timeText,
                        style: TextStyle(
                          fontSize: ResponsiveFlutter.of(context).fontSize(2),
                          color: Colors.white,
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
    );
  }

  return Get.defaultDialog(
    title: "Type of pickup request",
    content: SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          buildOptionCard(
            title: "Next day",
            subtitle: "Delivery",
            timeText: "24 hour",
            cardColor: UIColors.primaryColor2,
            onTap: () => Get.offAndToNamed('/merchant/pickup/request/1'),
          ),
          buildOptionCard(
            title: "Same day",
            subtitle: "Delivery",
            timeText: "12 hour",
            cardColor: UIColors.primaryColor2,
            onTap: () => Get.offAndToNamed('/merchant/pickup/request/2'),
          ),
        ],
      ),
    ),
  );
}

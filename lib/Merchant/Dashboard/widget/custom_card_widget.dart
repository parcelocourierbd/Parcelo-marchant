import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../GlobalUtils/UI_Colors.dart';

Widget customCardWidget({
  required String title,
  required String image,
  required VoidCallback ontap,
}) {
  return GestureDetector(
    onTap: ontap,
    child: Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 0.2,
      child: Container(
        height: 105,
        width: Get.width * 0.22,
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(image, scale: 14),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: UIColors.blackColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ),
  );
}

Widget customWidget({
  required String title,
  required String image,
  required VoidCallback ontap,
}) {
  return GestureDetector(
    onTap: ontap,
    child: Container(
      height: 90,
      width: Get.width * 0.22,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(image, scale: 14),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: UIColors.blackColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

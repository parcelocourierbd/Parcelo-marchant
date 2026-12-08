import 'package:flutter/material.dart';
import 'package:get/get.dart';

class QuickTechExitDialog {
  static Future<bool> show(BuildContext context) async {
    bool? shouldExit = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          "Exit App",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text("Do you really want to exit the app?"),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text("No", style: TextStyle(color: Colors.redAccent)),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text("Yes", style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );

    return shouldExit ?? false; // Default: stay if dismissed
  }
}

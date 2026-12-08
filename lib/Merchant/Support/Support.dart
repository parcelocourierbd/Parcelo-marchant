/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com
Description: Enhanced Support Screen with integrated message form and elegant UI
*/

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:percelo_merchant/GlobalUtils/Decoration.dart';
import 'package:percelo_merchant/GlobalUtils/UI_Colors.dart';
import 'package:percelo_merchant/Merchant/Utils/MerchantBottomBar.dart';
import 'package:percelo_merchant/Network/MerchantNetwork.dart';
import '../Dashboard/news/quick_tech_news_screen.dart';

class QuickTechIT_Support extends StatefulWidget {
  const QuickTechIT_Support({super.key});

  @override
  QuickTechIT_SupportState createState() => QuickTechIT_SupportState();
}

class QuickTechIT_SupportState extends State<QuickTechIT_Support> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController descriptionController = TextEditingController();

  final List<String> subject = [
    'Pickup',
    'Delivery',
    'Payment',
    'Billing & Charge',
    'Service',
    'Other'
  ];

  String? _selectedSubject;

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _launchURL(String url) async {
    final fbUri = Uri.parse(url);

    try {
      // Try to launch in Facebook app first
      bool launched = await launchUrl(
        fbUri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        // fallback to browser
        await launchUrl(fbUri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      // fallback to browser if error
      if (await canLaunchUrl(fbUri)) {
        await launchUrl(fbUri, mode: LaunchMode.platformDefault);
      } else {
        Get.snackbar(
          "Error",
          "Could not open the link.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          colorText: Colors.black,
        );
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        elevation: 0,
        backgroundColor: UIColors.primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text("Support", style: TextStyle(color: Colors.white)),
      ),
      backgroundColor: UIColors.pageBackground,
      bottomNavigationBar: MerchantBottomBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildContactCard(context),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔹 Hotline Section
            const Text("Hotline",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 5),
            const Text("01823403503",
                style: TextStyle(fontSize: 16, color: Colors.black87)),
            const SizedBox(height: 8),
            IconButton(
              onPressed: () => _launchURL('tel:+8801823403503'),
              icon: const Icon(Icons.call, color: UIColors.primaryColor),
              iconSize: 32,
            ),
            const Divider(),

            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Facebook Page",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                QuickTechCustomButton(
                  onTab: () => _launchURL('https://www.facebook.com/parcelocourier'),
                  color: Colors.blueAccent,
                  title: 'Visit Page',
                ),
              ],
            ),

            const Divider(),

            // 🔹 Integrated Send Message Form
            const SizedBox(height: 8),
            const Text("Get Support",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 10),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Subject",
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 5),
                  Container(
                    width: Get.width,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: CustomDecoration().textFieldDecoration(),
                    child: DropdownButtonFormField<String>(
                      hint: const Text("Please select"),
                      decoration: const InputDecoration(border: InputBorder.none),
                      validator: (value) =>
                      value == null ? "Please select a subject" : null,
                      isExpanded: true,
                      value: _selectedSubject,
                      onChanged: (newValue) =>
                          setState(() => _selectedSubject = newValue),
                      items: subject
                          .map((s) =>
                          DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text("Description",
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 5),
                  Container(
                    height: 100,
                    decoration: CustomDecoration().textFieldDecoration(),
                    child: TextFormField(
                      controller: descriptionController,
                      keyboardType: TextInputType.multiline,
                      maxLines: null,
                      validator: (value) => (value == null || value.isEmpty)
                          ? 'Please enter details'
                          : null,
                      decoration: const InputDecoration(
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                        border: InputBorder.none,
                        hintText: 'Enter your issue details...',
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Center(
                    child: QuickTechCustomButton(
                      onTab: () {
                        if (_formKey.currentState?.validate() ?? false) {
                          MerchantNetwork().support(
                            _selectedSubject!,
                            descriptionController.text,
                          );
                          setState(() {
                            _selectedSubject = null;
                            descriptionController.clear();
                          });
                          Get.snackbar("Success",
                              "Your message has been sent successfully!",
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.green.shade100,
                              colorText: Colors.black);
                        }
                      },
                      color: UIColors.primaryColor,
                      title: 'Submit',
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),

            // 🔹 Corporate Office Section
            const SizedBox(height: 8),
            const Text("Corporate Office",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            const Text(
              "House #08, Road #03, Dhour, Turag,  Uttara, Dhaka 1230",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 8),
            QuickTechCustomButton(
          onTab: () => _launchURL('https://www.google.com/maps/search/?api=1&query=V9RC%2BVR7%20Dhaka'),
              color: UIColors.primaryColor,
              title: 'View Map',
            ),
          ],
        ),
      ),
    );
  }
}

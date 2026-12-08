/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com;
Description: QuickTech IT maintain standard quality for Website and Creative Design
*/

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../GlobalUtils/UI_Colors.dart';
import '../../Models/DeliverymanModel.dart';
import '../../Models/PickupModel.dart';
import '../../Network/MerchantNetwork.dart';
import '../../responsive_flutter.dart';
import '../Utils/MerchantBottomBar.dart';

// ignore: camel_case_types
class QuickTechIT_Pickups extends StatefulWidget {
  const QuickTechIT_Pickups({super.key});

  @override
  QuickTechIT_PickupsState createState() => QuickTechIT_PickupsState();
}

// ignore: camel_case_types
class QuickTechIT_PickupsState extends State<QuickTechIT_Pickups> {
  List<PickupModel> pickups = [];
  List<DeliverymanModel> deliverymens = [];

  int startFrom = 0;
  bool isData = true;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future<bool> getData() async {
    if (isLoading || !isData) return true;

    setState(() => isLoading = true);

    try {
      List<PickupModel> fetchedPickups = await MerchantNetwork().getPickups(startFrom);
      if (fetchedPickups.length < 20) isData = false;

      for (var pickup in fetchedPickups) {
        pickups.add(pickup);

        // fetch deliveryman if assigned
        if (pickup.deliveryman != null) {
          DeliverymanModel deliveryman = await MerchantNetwork().getDeliveryMen(pickup.deliveryman);
          deliverymens.add(deliveryman);
        }
      }
    } finally {
      setState(() => isLoading = false);
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        elevation: 0,
        backgroundColor: UIColors.primaryColor,
        iconTheme: IconThemeData(color: Colors.black),
        automaticallyImplyLeading: false,
        title: Text("Pickup", style: TextStyle(color: Colors.black)),
      ),
      backgroundColor: UIColors.pageBackground,
      bottomNavigationBar: MerchantBottomBar(),
      body: NotificationListener<ScrollNotification>(
        onNotification: (scrollInfo) {
          if (scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent) {
            getData();
          }
          return true;
        },
        child: pickups.isEmpty && isLoading
            ? Center(child: CircularProgressIndicator())
            : pickups.isEmpty
            ? Center(child: Text("There is no pickup"))
            : RefreshIndicator(
          onRefresh: () async {
            setState(() {
              pickups.clear();
              deliverymens.clear();
              startFrom = 0;
              isData = true;
            });
            await getData();
          },
          child: SingleChildScrollView(
            padding: EdgeInsets.all(10),
            physics: AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: pickups.length,
                  itemBuilder: (context, index) => pickupItem(index),
                ),
                if (isLoading)
                  Center(child: CircularProgressIndicator()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget pickupItem(int index) {

    DeliverymanModel? deliveryman = deliverymens
        .firstWhereOrNull((d) => d.id == pickups[index].deliveryman);

    return InkWell(
      onTap: () => showPickupDetails(index, deliveryman),
      child: Container(
        margin: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.5), blurRadius: 4, offset: Offset(4, 4))],
        ),
        padding: EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              deliveryman?.name ?? "Not Assign",
              style: TextStyle(fontSize: 17),
            ),
            SizedBox(height: 2),
            Text(
              pickups[index].pickupAddress!,
              style: TextStyle(fontSize: 17),
            ),
            SizedBox(height: 2),
            Text(
              getPickupStatusText(pickups[index].status!),
              style: TextStyle(fontSize: 16, color: UIColors.primaryColor),
            ),
          ],
        ),
      ),
    );
  }

  void showPickupDetails(int index, DeliverymanModel? deliveryman) {
    final pickup = pickups[index];

    Get.defaultDialog(
      title: "Pickup Details",
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            detailRow("Pick up address", pickup.pickupAddress!),
            detailRow("Pick up type", pickup.pickuptype == 1
                ? "Next Day Delivery"
                : pickup.pickuptype == 2
                ? "Same Day Delivery"
                : "Not Assign"),
            if (pickup.note != null) detailRow("Note", pickup.note!),
            if (pickup.estimedparcel != null) detailRow("Estimated parcels", pickup.estimedparcel!),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: Text("Close"),
        ),
      ],
    );
  }

  Widget detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: ResponsiveFlutter.of(context).fontSize(1.8), color: Colors.grey[600])),
          SizedBox(height: 2),
          Text(value, style: TextStyle(fontSize: ResponsiveFlutter.of(context).fontSize(2.2))),
          SizedBox(height: 10),
        ],
      ),
    );
  }

  String getPickupStatusText(String status) {
    switch (status) {
      case "0":
        return "Not Assigned";
      case "1"  :
        return "Pending";
      case "2":
        return "Accepted";
      case "3":
        return "Cancelled";
      default:
        return "";
    }
  }
}
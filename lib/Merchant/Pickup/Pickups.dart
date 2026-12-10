/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com;
Description: QuickTech IT maintain standard quality for Website and Creative Design
*/

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Models/DeliverymanModel.dart';
import '../../Models/PickupModel.dart';
import '../../Network/MerchantNetwork.dart';
import '../../responsive_flutter.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';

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
      backgroundColor: AppTokens.bg,
      appBar: AppBar(
        backgroundColor: AppTokens.primary,
        foregroundColor: Colors.white,
        title: const Text('Pickups', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed('/merchant/pickup/request/1'),
        icon: const Icon(Icons.add),
        label: const Text('Request pickup'),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (scrollInfo) {
          if (scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 200) {
            getData();
          }
          return false;
        },
        child: pickups.isEmpty && isLoading
            ? const Center(child: CircularProgressIndicator())
            : pickups.isEmpty
                ? const EmptyState(icon: Icons.local_shipping_outlined, message: 'There is no pickup')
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
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(AppTokens.gap, AppTokens.gap, AppTokens.gap, 90),
                      itemCount: pickups.length + (isLoading ? 1 : 0),
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) => i >= pickups.length
                          ? const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()))
                          : pickupItem(i),
                    ),
                  ),
      ),
    );
  }

  ChipTone _tone(String? s) {
    switch (s) {
      case '2':
        return ChipTone.success;
      case '3':
        return ChipTone.danger;
      case '1':
        return ChipTone.warning;
      default:
        return ChipTone.neutral;
    }
  }

  Widget pickupItem(int index) {
    final deliveryman = deliverymens.firstWhereOrNull((d) => d.id == pickups[index].deliveryman);
    final p = pickups[index];
    return AppCard(
      onTap: () => showPickupDetails(index, deliveryman),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          StatusChip(getPickupStatusText(p.status ?? ''), tone: _tone(p.status)),
          const Spacer(),
          const Icon(Icons.chevron_right, color: AppTokens.textMuted),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          const Icon(Icons.two_wheeler, size: 18, color: AppTokens.textMuted),
          const SizedBox(width: 8),
          Text(deliveryman?.name ?? 'Rider not assigned yet',
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.location_on_outlined, size: 18, color: AppTokens.textMuted),
          const SizedBox(width: 8),
          Expanded(child: Text(p.pickupAddress ?? '-')),
        ]),
      ]),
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
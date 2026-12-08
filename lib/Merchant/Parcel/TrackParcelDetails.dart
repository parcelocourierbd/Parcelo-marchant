// ignore_for_file: file_names, library_prefixes


import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../GlobalUtils/UI_Colors.dart';
import '../../Models/ParcelTrackModel.dart' as oldParcelTrackModel;
import '../../Network/MerchantNetwork.dart';
import 'model/track_parcel_model.dart' as trackModel;

class QuickTechITTrackParcelDetails extends StatefulWidget {
  const QuickTechITTrackParcelDetails({super.key});

  @override
  QuickTechITTrackParcelDetailsState createState() =>
      QuickTechITTrackParcelDetailsState();
}

class QuickTechITTrackParcelDetailsState
    extends State<QuickTechITTrackParcelDetails> {
  late String trackId;
  oldParcelTrackModel.ParcelTrackModel? trackRecords;
  oldParcelTrackModel.Data? parcel;

  @override
  void initState() {
    super.initState();
    trackId = Get.parameters['trackId'] ?? '';
    _fetchParcelDetails();
  }

  Future<void> _fetchParcelDetails() async {
    final data = await MerchantNetwork().getParcelNotes(trackId);
    if (!mounted) return;

    setState(() {
      trackRecords = data;
      parcel = trackRecords?.data;
    });
  }

  @override
  Widget build(BuildContext context) {
    double fontSize(double scale) =>
        MediaQuery.of(context).textScaleFactor * scale * 4;

    return Scaffold(
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        elevation: 0,
        backgroundColor: UIColors.primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        automaticallyImplyLeading: true,
        title: const Text("Track Parcel", style: TextStyle(color: Colors.white)),
      ),
      backgroundColor: UIColors.pageBackground,
      body: trackRecords == null
          ? const Center(child: CircularProgressIndicator())
          : trackRecords!.success == false
          ? Center(child: Text(trackRecords?.message??''))
          : parcel == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (parcel != null) ..._buildParcelInfo(context, parcel!, fontSize),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildParcelInfo(BuildContext context, oldParcelTrackModel.Data parcel,
      double Function(double) fontSize) {
    return [
      if (parcel.trackingCode != null) ...[
        Text("Tracking Id", style: TextStyle(fontSize: fontSize(2), color: Colors.grey[600])),
        const SizedBox(height: 2),
        Text(parcel.trackingCode!, style: TextStyle(fontSize: fontSize(2.5))),
        const SizedBox(height: 10),
      ],
      if (parcel.recipientName != null) ...[
        Text("Customer Name", style: TextStyle(fontSize: fontSize(2), color: Colors.grey[600])),
        const SizedBox(height: 2),
        Text(parcel.recipientName!, style: TextStyle(fontSize: fontSize(2.5))),
        const SizedBox(height: 10),
      ],
      if (parcel.recipientAddress != null) ...[
        Text("Customer Address", style: TextStyle(fontSize: fontSize(2), color: Colors.grey[600])),
        const SizedBox(height: 2),
        Text(parcel.recipientAddress!, style: TextStyle(fontSize: fontSize(2.5))),
        const SizedBox(height: 10),
      ],
      if (parcel.recipientPhone != null) ...[
        Text("Customer Phone", style: TextStyle(fontSize: fontSize(2), color: Colors.grey[600])),
        const SizedBox(height: 2),
        Text(parcel.recipientPhone!, style: TextStyle(fontSize: fontSize(2.5))),
        const SizedBox(height: 10),
      ],
      if (parcel.productWeight != null) ...[
        Text("Weight", style: TextStyle(fontSize: fontSize(2), color: Colors.grey[600])),
        const SizedBox(height: 2),
        Text(parcel.productWeight!.toString(), style: TextStyle(fontSize: fontSize(2.5))),
        const SizedBox(height: 10),
      ],
      if (parcel.productPrice != null) ...[
        Text("Price", style: TextStyle(fontSize: fontSize(2), color: Colors.grey[600])),
        const SizedBox(height: 2),
        Text(parcel.productPrice!.toString(), style: TextStyle(fontSize: fontSize(2.5))),
        const SizedBox(height: 10),
      ],
      if (parcel.deliveryCharge != null) ...[
        Text("Delivery Charge", style: TextStyle(fontSize: fontSize(2), color: Colors.grey[600])),
        const SizedBox(height: 2),
        Text(parcel.deliveryCharge!.toString(), style: TextStyle(fontSize: fontSize(2.5))),
        const SizedBox(height: 10),
      ],
      if (parcel.cod != null) ...[
        Text("COD", style: TextStyle(fontSize: fontSize(2), color: Colors.grey[600])),
        const SizedBox(height: 2),
        Text(parcel.cod!.toString(), style: TextStyle(fontSize: fontSize(2.5))),
        const SizedBox(height: 10),
      ],
      Text("Sub Total", style: TextStyle(fontSize: fontSize(2), color: Colors.grey[600])),
      const SizedBox(height: 2),
      Text(
        "${(parcel.cod ?? 0) - (parcel.deliveryCharge ?? 0)}",
        style: TextStyle(fontSize: fontSize(2.5)),
      ),
      const SizedBox(height: 10),
      if (parcel.updatedAt != null) ...[
        Text("Last Update and Time", style: TextStyle(fontSize: fontSize(2), color: Colors.grey[600])),
        const SizedBox(height: 2),
        Text(DateFormat.yMMMd().add_Hms().format(DateTime.parse(parcel.updatedAt!)), style: TextStyle(fontSize: fontSize(2.5))),
        const SizedBox(height: 10),
      ],
      Text("Note", style: TextStyle(fontSize: fontSize(2), color: Colors.grey[600])),
      const SizedBox(height: 2),
      Text(parcel.note ?? "", style: TextStyle(fontSize: fontSize(2.5))),
      const SizedBox(height: 10),
    ];
  }

  Widget trackItem(trackModel.Datum item) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DateFormat.jm().format(DateTime.parse(item.createdAt.toString())), style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 3),
            Text(DateFormat.yMMMd().format(DateTime.parse(item.createdAt.toString())), style: const TextStyle(fontSize: 12)),
          ],
        ),
        const SizedBox(width: 10),
        Column(
          children: [
            Container(width: 3, height: 25, color: Colors.grey.withValues(alpha: 0.5)),
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                color: UIColors.primaryColor,
              ),
              child: const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 20),
            ),
            Container(width: 3, height: 25, color: Colors.grey.withValues(alpha: 0.5)),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(item.note ?? "", style: const TextStyle(fontSize: 14)),
        ),
      ],
    );
  }
}

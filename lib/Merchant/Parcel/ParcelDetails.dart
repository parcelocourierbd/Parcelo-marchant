/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com;
Description: QuickTech IT maintain standard quality for Website and Creative Design
*/

import 'dart:async';
import 'dart:io';
import 'package:external_path/external_path.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
// import 'package:open_filex/open_filex.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:percelo_merchant/Merchant/Parcel/track_parcel_notes_view.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:printing/printing.dart';

import '../../GlobalUtils/UI_Colors.dart';
import '../../Models/ParcelDetailModel.dart';
import '../../Network/MerchantNetwork.dart';
import '../../responsive_flutter.dart';
import '../Utils/MerchantBottomBar.dart';

// ignore: camel_case_types
class QuickTechIT_ParcelDetails extends StatefulWidget {
  const QuickTechIT_ParcelDetails({super.key});

  @override
  QuickTechIT_ParcelDetailsState createState() =>
      QuickTechIT_ParcelDetailsState();
}

// ignore: camel_case_types
class QuickTechIT_ParcelDetailsState extends State<QuickTechIT_ParcelDetails> {
  String? parcelId = Get.parameters['id'];

  ParcelDetailModel? parcel; // Make it nullable
  Timer? _timer; // Store the timer reference
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getData();
      _timer = Timer.periodic(Duration(seconds: 5), (_) => getData());
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // Cancel the timer when widget is disposed
    super.dispose();
  }

  getData() {
    MerchantNetwork().getParcelDetails(parcelId ?? '').then((value) {
      if (mounted) {
        setState(() {
          parcel = value;
          _isLoading = false;
        });
      }
    }).catchError((error) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
        elevation: 0,
        backgroundColor: UIColors.primaryColor,
        iconTheme: IconThemeData(color: Colors.white),
        automaticallyImplyLeading: false,
        title: Text(
          "Parcel details",
          style: TextStyle(color: Colors.white),
        ),
      ),
      backgroundColor: UIColors.pageBackground,
      bottomNavigationBar: MerchantBottomBar(),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : parcel == null
          ? Center(child: Text("Failed to load parcel details"))
          : SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(15, 15, 15, 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (parcel!.trackingCode != null) ...[
              Text(
                "Tracking ID",
                style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    color: Colors.grey[600]),
                textAlign: TextAlign.justify,
              ),
              SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    parcel!.trackingCode,
                    style: TextStyle(
                        fontSize: ResponsiveFlutter.of(context).fontSize(2.5)),
                    textAlign: TextAlign.justify,
                    overflow: TextOverflow.ellipsis,
                  ),SizedBox(width: 10,),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 20),
                    tooltip: 'Copy Tracking ID',
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: parcel!.trackingCode));
                      Get.snackbar(
                        'Copied',
                        'Tracking ID copied to clipboard',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.green.shade100,
                        colorText: Colors.black,
                        duration: const Duration(seconds: 2),
                      );
                    },
                  ),
                ],
              ),
              SizedBox(height: 10),
            ],
            if (parcel!.recipientName != null) ...[
              Text(
                "Customer's Name",
                style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    color: Colors.grey[600]),
                textAlign: TextAlign.justify,
              ),
              SizedBox(height: 2),
              Text(
                parcel!.recipientName,
                style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2.5)),
                textAlign: TextAlign.justify,
              ),
              SizedBox(height: 10),
            ],
            if (parcel!.recipientAddress != null) ...[
              Text(
                "Customer's address",
                style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    color: Colors.grey[600]),
                textAlign: TextAlign.justify,
              ),
              SizedBox(height: 2),
              Text(
                parcel!.recipientAddress,
                style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2)),
                textAlign: TextAlign.justify,
              ),
              SizedBox(height: 10),
            ],
            if (parcel!.recipientPhone != null) ...[
              Text(
                "Customer's phone",
                style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    color: Colors.grey[600]),
                textAlign: TextAlign.justify,
              ),
              SizedBox(height: 2),
              Text(
                parcel!.recipientPhone.toString(),
                style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2.5)),
                textAlign: TextAlign.justify,
              ),
              SizedBox(height: 10),
            ],
            if (parcel!.productWeight != null) ...[
              Text(
                "weight ",
                style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    color: Colors.grey[600]),
                textAlign: TextAlign.justify,
              ),
              SizedBox(height: 2),
              Text(
                parcel!.productWeight.toString(),
                style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2.5)),
                textAlign: TextAlign.justify,
              ),
              SizedBox(height: 10),
            ],
            if (parcel!.productPrice != null) ...[
              Text(
                "price ",
                style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    color: Colors.grey[600]),
                textAlign: TextAlign.justify,
              ),
              SizedBox(height: 2),
              Text(
                parcel!.productPrice.toString(),
                style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2.5)),
                textAlign: TextAlign.justify,
              ),
              SizedBox(height: 10),
            ],
            if (parcel!.deliveryCharge != null) ...[
              Text(
                "Delivery charges",
                style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    color: Colors.grey[600]),
                textAlign: TextAlign.justify,
              ),
              SizedBox(height: 2),
              Text(
                parcel!.deliveryCharge.toString(),
                style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2.5)),
                textAlign: TextAlign.justify,
              ),
              SizedBox(height: 10),
            ],
            if (parcel!.cod != null) ...[
              Text(
                "COD",
                style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    color: Colors.grey[600]),
                textAlign: TextAlign.justify,
              ),
              SizedBox(height: 2),
              Text(
                parcel!.cod.toString(),
                style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2.5)),
                textAlign: TextAlign.justify,
              ),
              SizedBox(height: 10),
            ],
            if (parcel!.status == 0) ...[
              Container(
                width: Get.width,
                decoration: BoxDecoration(
                  color: UIColors.primaryColor,
                  borderRadius: BorderRadius.circular(0),
                ),
                child: TextButton(
                  onPressed: () async {
                    var status = Permission.storage;
                    if (await status.isGranted) {
                      generateParcelInvoice();
                    } else {
                      if (await status.request().isGranted) {
                        generateParcelInvoice();
                      }
                    }
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all(
                        UIColors.primaryColor),
                  ),
                  child: Text(
                    "receipt",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: ResponsiveFlutter.of(context)
                            .fontSize(2.2)),
                  ),
                ),
              ),
              SizedBox(height: 10),
            ],
            Container(
              width: Get.width,
              decoration: BoxDecoration(
                color: UIColors.primaryColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: TextButton(
                onPressed: () {

                    Get.toNamed(
                        '/merchant/parcel/edit/${parcel!.trackingCode}');

                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(
                    UIColors.primaryColor,
                  ),
                ),
                child: Text(
                  "Edit" ,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: ResponsiveFlutter.of(context)
                          .fontSize(2.2)),
                ),
              ),
            ),
            SizedBox(height: 12,),
            parcel!.status != 1?  Container(
              width: Get.width,
              decoration: BoxDecoration(
                color: UIColors.primaryColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: TextButton(
                onPressed: () {

                    Get.to(() => TrackParcelDetailsView(
                      trackParcelId: parcel!.trackingCode,
                    ));

                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(
                    UIColors.primaryColor,
                  ),
                ),
                child: Text(
                  "Track parcels",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: ResponsiveFlutter.of(context)
                          .fontSize(2.2)),
                ),
              ),
            ):
            SizedBox(height: 70),
          ],
        ),
      ),
    );
  }

  void generateParcelInvoice() async {
    if (parcel == null) return;

    final pw.Document pdf = pw.Document();

    const imageProvider =  AssetImage('assets/images/logo.png');

    final image = await flutterImageProvider(imageProvider);

    pdf.addPage(pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return <pw.Widget>[
            pw.Container(
                child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text("Parcel Receipt"),
                            pw.Text("রশিদ- ${parcel!.invoiceNo}"),
                          ]),
                      pw.Divider(color: PdfColors.grey),
                      pw.SizedBox(height: 20),
                      pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Image(image, width: 120),
                            pw.BarcodeWidget(
                                barcode: pw.Barcode.qrCode(),
                                data:
                                "${MerchantNetwork.rootUrl}track/parcel/${parcel!.trackingCode}",
                                width: 70,
                                height: 70),
                          ]),
                      pw.SizedBox(height: 20),
                      pw.Container(
                          width: double.infinity,
                          padding: pw.EdgeInsets.all(10),
                          decoration: pw.BoxDecoration(
                              border: pw.Border.all(color: PdfColors.grey)),
                          child: pw.Text(
                              DateFormat.yMMMd()
                                  .format(DateTime.parse(parcel!.createdAt)),
                              style: pw.TextStyle(fontSize: 18),
                              textAlign: pw.TextAlign.center)),
                      pw.SizedBox(height: 20),
                      pw.Text("Merchant : ${parcel!.firstName}",
                          style: pw.TextStyle(fontSize: 15)),
                      pw.Text("0${parcel!.phoneNumber}",
                          style: pw.TextStyle(fontSize: 15)),
                      pw.SizedBox(height: 20),
                      pw.Text("Customer : ${parcel!.recipientName}",
                          style: pw.TextStyle(fontSize: 15)),
                      pw.Text("0${parcel!.recipientPhone}",
                          style: pw.TextStyle(fontSize: 15)),
                      pw.SizedBox(height: 20),
                      pw.Text("Address : ${parcel!.recipientAddress}",
                          style: pw.TextStyle(fontSize: 15)),
                      pw.SizedBox(height: 20),
                      pw.Text("instructions", style: pw.TextStyle(fontSize: 15)),
                      pw.SizedBox(height: 10),
                      pw.Container(
                        width: double.infinity,
                        padding: pw.EdgeInsets.all(10),
                        decoration: pw.BoxDecoration(
                            border: pw.Border.all(color: PdfColors.black)),
                        child: pw.Row(
                            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Expanded(
                                flex: 1,
                                child: pw.Text("COD",
                                    style: pw.TextStyle(fontSize: 15),
                                    textAlign: pw.TextAlign.center),
                              ),
                              pw.Container(
                                width: 2,
                                height: 30,
                                color: PdfColors.black,
                              ),
                              pw.Expanded(
                                flex: 1,
                                child: pw.Text("Tk${parcel!.cod}",
                                    style: pw.TextStyle(fontSize: 15),
                                    textAlign: pw.TextAlign.center),
                              ),
                            ]),
                      ),
                      pw.SizedBox(height: 20),
                      pw.Row(children: [
                        pw.Expanded(
                            flex: 1,
                            child: pw.Container(
                                child: pw.Row(children: [
                                  pw.Container(
                                    decoration: pw.BoxDecoration(
                                        border: pw.Border.all(color: PdfColors.grey)),
                                    height: 10,
                                    width: 10,
                                  ),
                                  pw.SizedBox(width: 20),
                                  pw.Text("Delivery"),
                                ]))),
                        pw.Expanded(
                            flex: 1,
                            child: pw.Container(
                                child: pw.Row(children: [
                                  pw.Container(
                                    decoration: pw.BoxDecoration(
                                        border: pw.Border.all(color: PdfColors.grey)),
                                    height: 10,
                                    width: 10,
                                  ),
                                  pw.SizedBox(width: 20),
                                  pw.Text("cancelled"),
                                ]))),
                        pw.Expanded(
                            flex: 1,
                            child: pw.Container(
                                child: pw.Row(children: [
                                  pw.Container(
                                    decoration: pw.BoxDecoration(
                                        border: pw.Border.all(color: PdfColors.grey)),
                                    height: 10,
                                    width: 10,
                                  ),
                                  pw.SizedBox(width: 20),
                                  pw.Text("HOLD"),
                                ])))
                      ]),
                      pw.SizedBox(height: 20),
                      pw.Divider(color: PdfColors.black),
                      pw.SizedBox(height: 20),
                      pw.Container(
                          width: double.infinity,
                          child: pw.Text(
                              "NOTE: IF LOST, PLEASE RETURN TO ADDRESS- 536, Shameem Sharani, West Shewrapara 1216 Dhaka, Dhaka Division, Bangladesh\nPHONE: 01303-355623 EMAIL: info@sparkdelivery.com.bd"
                                  .toUpperCase(),
                              textAlign: pw.TextAlign.center,
                              style: pw.TextStyle(fontSize: 15)))
                    ]))
          ];
        }));

    String newPath = await ExternalPath.getExternalStoragePublicDirectory(
        ExternalPath.DIRECTORY_DOWNLOAD);
    String fullPath = "$newPath/Parcel_Invoice_${parcel!.id}.pdf";
    final File file = File(fullPath);

    if (file.existsSync()) {
      Get.snackbar("Already Download", "Invoice already downloaded",
          snackPosition: SnackPosition.TOP,
          backgroundColor: UIColors.primaryColor2,
          colorText: Colors.white,
          duration: Duration(seconds: 10),
          mainButton: TextButton(
            child: Text(
              "Open",
              style: TextStyle(color: UIColors.primaryColor),
            ),
            onPressed: () {
              // OpenFilex.open(fullPath);
            },
          ));
    } else {
      try {
        await file.writeAsBytes(await pdf.save());

        Get.snackbar("Download Complete", "Invoice saved into downloads folder",
            snackPosition: SnackPosition.TOP,
            backgroundColor: UIColors.primaryColor2,
            colorText: Colors.white,
            duration: Duration(seconds: 10),
            mainButton: TextButton(
              child: Text(
                "Open",
                style: TextStyle(color: UIColors.primaryColor),
              ),
              onPressed: () {
                // OpenFilex.open(fullPath);
              },
            ));
      } catch (e) {
        Get.snackbar("Download Failed", "Something went wrong",
            snackPosition: SnackPosition.TOP,
            backgroundColor: UIColors.primaryColor2,
            colorText: Colors.white,
            duration: Duration(seconds: 10));
      }
    }
  }
}
/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com;
Description: QuickTech IT maintain standard quality for Website and Creative Design
*/

import 'dart:io';
import 'package:external_path/external_path.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
// import 'package:open_filex/open_filex.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../GlobalUtils/UI_Colors.dart';
import '../../Models/PaymentModel.dart';
import '../../Network/MerchantNetwork.dart';
import '../Utils/MerchantBottomBar.dart';

class QuickTechIT_Payments extends StatefulWidget {
  const QuickTechIT_Payments({super.key});

  @override
  QuickTechIT_PaymentsState createState() => QuickTechIT_PaymentsState();
}

class QuickTechIT_PaymentsState extends State<QuickTechIT_Payments> {
  List<PaymentModel> payments = [];
  List<String> amounts = [];
  List<List<Parcel>> allParcels = [];

  int startFrom = 0;
  bool isDataAvailable = true;
  bool isLoading = false;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _fetchPayments();
  }

  Future<void> _fetchPayments() async {
    if (isLoading || !isDataAvailable) return;

    setState(() => isLoading = true);

    try {
      final newPayments = await MerchantNetwork().getPayments(startFrom);

      if (newPayments.isEmpty) {
        setState(() => isDataAvailable = false);
        return;
      }

      List<String> newAmounts = [];
      List<List<Parcel>> newAllParcels = [];

      for (var payment in newPayments) {
        try {
          final paymentId = payment.id?.toString();
          if (paymentId == null || paymentId.isEmpty) {
            if (kDebugMode) {
              print('Warning: Invalid payment ID: ${payment.id}');
            }
            newAmounts.add("0.00");
            newAllParcels.add([]);
            continue;
          }

          final parcelsData = await MerchantNetwork().getParcelPayments(paymentId);

          double totalAmount = 0.0;
          List<Parcel> parcelList = [];

          for (var p in parcelsData) {
            try {
              final codAmount = _parseToDouble(p.cod) ?? 0.0;
              final codCharge = _parseToDouble(p.codCharge) ?? 0.0;
              final deliveryCharge = _parseToDouble(p.deliveryCharge) ?? 0.0;
              final merchantAmount = _parseToDouble(p.merchantAmount) ?? 0.0;

              final subTotal = codAmount - (codCharge + deliveryCharge);

              parcelList.add(Parcel(
                p.trackingCode ?? 'N/A',
                p.recipientName ?? 'N/A',
                p.recipientPhone?.toString() ?? 'N/A',
                codAmount.toStringAsFixed(2),
                (codCharge + deliveryCharge).toStringAsFixed(2),
                subTotal.toStringAsFixed(2),
                merchantAmount.toStringAsFixed(2),
              ));

              totalAmount += merchantAmount;
            } catch (e) {
              if (kDebugMode) {
                print('Error processing parcel ${p.trackingCode}: $e');
              }
              // Continue with next parcel even if one fails
            }
          }

          newAmounts.add(totalAmount.toStringAsFixed(2));
          newAllParcels.add(parcelList);

        } catch (e, stackTrace) {
          if (kDebugMode) {
            print('Error processing payment ${payment.id}: $e');
            print('Stack trace: $stackTrace');
          }
          newAmounts.add("0.00");
          newAllParcels.add([]);
        }
      }

      setState(() {
        payments.addAll(newPayments);
        amounts.addAll(newAmounts);
        allParcels.addAll(newAllParcels);
        startFrom += newPayments.length;
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching payments: $e');
      }
      Get.snackbar(
        "Error",
        "Failed to load payments",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      if(mounted) {
     setState(() => isLoading = false);
      }
    }
  }

  Future<void> _refreshData() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
      payments.clear();
      amounts.clear();
      allParcels.clear();
      startFrom = 0;
      isDataAvailable = true;
    });

    await _fetchPayments();

    setState(() => _isRefreshing = false);
  }

  // Helper method to safely parse dynamic values to double
  double? _parseToDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      // Remove any non-numeric characters except decimal point and negative sign
      final cleaned = value.replaceAll(RegExp(r'[^\d.-]'), '');
      return double.tryParse(cleaned);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        elevation: 0,
        backgroundColor: UIColors.primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        automaticallyImplyLeading: true,
        title: const Text("Payments", style: TextStyle(color: Colors.white)),
      ),
      backgroundColor: UIColors.pageBackground,
      bottomNavigationBar: MerchantBottomBar(),
      body: NotificationListener<ScrollNotification>(
        onNotification: (scrollInfo) {
          if (scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 100 &&
              !isLoading &&
              isDataAvailable) {
            _fetchPayments();
          }
          return true;
        },
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (payments.isEmpty && isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (payments.isEmpty && !isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("No payment available", style: TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _refreshData,
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: ListView.builder(
        padding: const EdgeInsets.all(10),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: payments.length + (isLoading ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == payments.length) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            );
          }
          return _paymentItem(index);
        },
      ),
    );
  }

  Widget _paymentItem(int index) {
    return InkWell(
      onTap: () async {
        await _generateInvoice(index);
      },
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withAlpha(50),
              blurRadius: 4,
              offset: const Offset(4, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    "Bill Amount: ${amounts[index]} ৳",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
                ),
                Text(
                  "Billing ID: ${payments[index].id}",
                  style: TextStyle(color: UIColors.primaryColor),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              "Date: ${payments[index].createdAt}",
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 5),
            Text(
              "Parcels: ${allParcels[index].length}",
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generateInvoice(int index) async {
    try {
      final pdf = pw.Document();
      final pref = GetStorage();

      final imageProvider = const AssetImage('assets/images/logo.png');
      final image = await flutterImageProvider(imageProvider);

      final parcels = allParcels[index];

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Image(image, width: 100),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text("Invoice #: ${payments[index].id}",
                          style: const pw.TextStyle(fontSize: 12)),
                      pw.Text(
                          "Date: ${DateFormat.yMMMMd().format(DateTime.parse(payments[index].createdAt.toString()))}",
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.Text(
                          "Time: ${DateFormat.jms().format(DateTime.parse(payments[index].createdAt.toString()))}",
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.Text("Merchant: ${pref.read('userName') ?? 'N/A'}",
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.Text(
                          "Merchant Phone: 0${pref.read('userPhone')?.toString() ?? 'N/A'}",
                          style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Text("Payment Invoice",
                  style:  pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),

              parcels.isEmpty
                  ? pw.Center(
                  child: pw.Text("No parcel data available",
                      style: const pw.TextStyle(fontSize: 12)))
                  : pw.Table(
                border: pw.TableBorder.all(),
                children: [
                  pw.TableRow(
                    decoration: pw.BoxDecoration(color: PdfColors.grey300),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Tracking ID',
                            style:  pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Name',
                            style:  pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Phone',
                            style:  pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Total',
                            style:  pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Charge',
                            style:  pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Sub Total',
                            style:  pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Payment',
                            style:  pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                      ),
                    ],
                  ),
                  ...parcels.map((p) => pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(p.trackingId,
                            style: const pw.TextStyle(fontSize: 9)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(p.name,
                            style: const pw.TextStyle(fontSize: 9)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(p.phone,
                            style: const pw.TextStyle(fontSize: 9)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(p.total,
                            style: const pw.TextStyle(fontSize: 9)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(p.charge,
                            style: const pw.TextStyle(fontSize: 9)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(p.subTotal,
                            style: const pw.TextStyle(fontSize: 9)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Text(p.payment,
                            style: const pw.TextStyle(fontSize: 9)),
                      ),
                    ],
                  )).toList(),
                ],
              ),
              pw.SizedBox(height: 30),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                  borderRadius: pw.BorderRadius.circular(5),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Total Amount:',
                        style:  pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                    pw.Text('${amounts[index]} ৳',
                        style:  pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Generated by QuickTech IT Merchant App',
                  style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey)),
            ];
          },
        ),
      );

      final downloadsDir = await ExternalPath.getExternalStoragePublicDirectory(
          ExternalPath.DIRECTORY_DOWNLOAD);
      final filePath = '$downloadsDir/Payment_Invoice_${payments[index].id}.pdf';
      final file = File(filePath);

      await file.writeAsBytes(await pdf.save());

      Get.snackbar(
        "Download Complete",
        "Invoice saved to downloads folder",
        snackPosition: SnackPosition.TOP,
        backgroundColor: UIColors.primaryColor,
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
        mainButton: TextButton(
          child: const Text("Open", style: TextStyle(color: Colors.white)),
          onPressed: (){},
          // onPressed: () => OpenFilex.open(filePath),
        ),
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error generating PDF: $e');
      }
      Get.snackbar(
        "Error",
        "Failed to generate invoice",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}

class Parcel {
  final String trackingId;
  final String name;
  final String phone;
  final String total;
  final String charge;
  final String subTotal;
  final String payment;

  const Parcel(this.trackingId, this.name, this.phone, this.total, this.charge,
      this.subTotal, this.payment);
}
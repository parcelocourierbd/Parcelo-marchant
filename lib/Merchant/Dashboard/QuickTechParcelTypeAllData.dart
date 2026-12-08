import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../GlobalUtils/UI_Colors.dart';
import '../../Models/ParcelModel.dart';
import '../controller/quick_tech_parcel_controller.dart';

class QuickTechDashboardParcelTypeScreen extends StatefulWidget {
  final String title;
  const QuickTechDashboardParcelTypeScreen({super.key, required this.title});

  @override
  State<QuickTechDashboardParcelTypeScreen> createState() =>
      _QuickTechDashboardParcelTypeScreenState();
}
String _formatDateTime(String? dateTimeString) {
  if (dateTimeString == null || dateTimeString.isEmpty) return '';
  try {
    DateTime parsedDate = DateTime.parse(dateTimeString).toLocal();
    return DateFormat('yyyy-MM-dd hh:mm a').format(parsedDate);
  } catch (e) {
    return dateTimeString;
  }
}


class _QuickTechDashboardParcelTypeScreenState
    extends State<QuickTechDashboardParcelTypeScreen> {
  final parcelController = Get.put(QuickTechParcelController());

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(20),
            ),
          ),
          elevation: 0,
          backgroundColor: UIColors.primaryColor,
          iconTheme: IconThemeData(color: Colors.black),
          automaticallyImplyLeading: false,
          // leading: IconButton(
          //   icon: Icon(Icons.arrow_back, color: Colors.black),
          //   onPressed: () => Get.back(),
          // ),
          title: Text(
            widget.title,
            style: TextStyle(color: Colors.white),
          )),
      body: Obx(
        () => parcelController.dashboardParcelTypeData.isEmpty
            ? Center(
                child: Text('No Data Fount'),
              )
            : ListView.builder(
                shrinkWrap: true,
                scrollDirection: Axis.vertical,
                itemCount: parcelController
                    .dashboardParcelTypeData.length,
                itemBuilder: (BuildContext context, int index) {
                  return parcelItem(parcelController.dashboardParcelTypeData
                      .elementAt(index));
                },
              ),
      ),
    );
  }

  Widget parcelItem(Parcels item) {
    return InkWell(
        onTap: () {
          Get.toNamed('/merchant/parcel/details/${item.trackingCode}');
        },
        child: Container(
          margin: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.5),
                blurRadius: 4,
                offset: Offset(4, 4), // changes position of shadow
              ),
            ],
          ),
          padding: EdgeInsets.all(10),
          child: Column(
            children: [
              SizedBox(
                width: Get.width,
                child: Text(
                  item.recipientName??'',
                  style: TextStyle(fontSize: 17),
                ),
              ),
              SizedBox(
                width: Get.width,
                child: Text(
                  item.recipientPhone.toString(),
                  style: TextStyle(fontSize: 16),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "COD=${item.cod} Charge=${item.deliveryCharge}",
                    style: TextStyle(fontSize: 15),
                  ),
                  Text(
                    (() {
                      if (item.merchantpayStatus == "1") {
                        return "paid";
                      } else if (item.merchantpayStatus == "2") {
                        return "unpaid";
                      } else {
                        return '';
                      }
                    })(),
                    style: TextStyle(
                      fontSize: 15,
                      color: UIColors.primaryColor,
                    ),
                  )
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    GetStorage().read(item.status.toString()),
                    style:
                        TextStyle(fontSize: 16, color: UIColors.primaryColor),
                  ),

                  Text(
                    _formatDateTime(item.createdAt),
                    style: const TextStyle(fontSize: 15),
                  )
                ],
              ),
              SizedBox(
                height: 5,
              ),
              SizedBox(
                height: 35,
                child: ListView.builder(
                    shrinkWrap: true,
                    scrollDirection: Axis.horizontal,
                    itemCount: item.lots?.length??0,
                    itemBuilder: (context, indexs) {
                      return Container(
                        padding: EdgeInsets.all(4),
                        margin: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.green.shade200,
                        ),
                        child: Text('${item.lots?[indexs].lotNo}'),
                      );
                    }),
              )
            ],
          ),
        ));
  }
}

/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com;
Description: QuickTech IT maintain standard quality for Website and Creative Design
*/

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../GlobalUtils/UI_Colors.dart';
import '../../Models/ParcelModel.dart';
import '../../Network/MerchantNetwork.dart';
import '../Utils/MerchantBottomBar.dart';

// ignore: camel_case_types
class QuickTechIT_Parcels extends StatefulWidget {
  const QuickTechIT_Parcels({super.key});

  @override
  QuickTechIT_ParcelsState createState() => QuickTechIT_ParcelsState();
}

// ignore: camel_case_types
class QuickTechIT_ParcelsState extends State<QuickTechIT_Parcels> {
  List<Parcels> parcels = [];

  int startFrom = 0;
  bool noDataFound = false;
  bool isData = true;
  bool isLoading = false;
  bool showSearchWidgets = false;
  List<Parcels> searchedParcels = [];
  var searchTextController = TextEditingController();

  void initState() {
    getData();

    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  Future<bool> getData() async {
    if (!isLoading) {
      if (isData) {
        setState(() {
          isLoading = true;
        });
        await MerchantNetwork().getParcels(startFrom).then((value) {
          if (value.length < 20) {
            isData = false;
          }
          setState(() {
            parcels = value;
            isLoading = false;
          });
        });
      }
    }
    return true;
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
            // leading: IconButton(
            //   icon: Icon(Icons.arrow_back, color: Colors.black),
            //   onPressed: () => Get.back(),
            // ),
            title: Text(
              "Parcel",
              style: TextStyle(color: Colors.white),
            )),
        backgroundColor: UIColors.pageBackground,
        // endDrawer: NavigationDrawer(),
        bottomNavigationBar: MerchantBottomBar(),
        body: NotificationListener<ScrollNotification>(
          onNotification: (ScrollNotification scrollInfo) {
            if (scrollInfo.metrics.maxScrollExtent ==
                scrollInfo.metrics.pixels) {
              getData();
            }
            return true;
          },
          child: parcels.isEmpty && isLoading
              ? Center(
                  child: CircularProgressIndicator(),
                )
              : parcels.isEmpty
                  ? Center(
                      child: Text("no parcel"),
                    )
                  : RefreshIndicator(
                      onRefresh: () {
                        setState(() {
                          parcels.clear();
                          startFrom = 0;
                          isData = true;
                        });
                        return getData();
                      },
                      child: SingleChildScrollView(
                          padding: EdgeInsets.all(5),
                          physics: AlwaysScrollableScrollPhysics(),
                          child: Column(
                            children: [
                              if (showSearchWidgets == false) Row(
                                      children: [
                                        Spacer(),
                                        Container(
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            color: Colors.grey.shade300,
                                          ),
                                          child: TextButton.icon(
                                            onPressed: () {
                                              setState(() {
                                                showSearchWidgets = true;
                                              });
                                            },
                                            icon: Icon(
                                              Icons.search,
                                              color: UIColors.primaryColor,
                                            ),
                                            label: Text(
                                              "Search",
                                              style: TextStyle(
                                                color: UIColors.primaryColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 10,
                                        ),
                                        Align(
                                          alignment: Alignment.topRight,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: Colors.grey.shade300,
                                            ),
                                            child: TextButton(
                                              onPressed: () {
                                                setState(() {
                                                  // parcels.sort((a, b) {
                                                  //   return a.createdAt
                                                  //       .compareTo(b.createdAt);
                                                  // });
                                                  //searchParcelsByDate();
                                                  showDateRange();
                                                });
                                              },
                                              child: Text(
                                                "Sort by date",
                                                style: TextStyle(
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ) else Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          15, 15, 15, 15),
                                      child: Column(
                                        children: [
                                          Container(
                                            padding: EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              color: Colors.grey.shade300,
                                            ),
                                            child: TextField(
                                              controller: searchTextController,
                                              decoration: InputDecoration(
                                                  border: InputBorder.none,
                                                  hintText:
                                                      "Type name/number, then hit search"),
                                            ),
                                          ),
                                          SizedBox(
                                            height: 10,
                                          ),
                                          SizedBox(
                                            width: double.infinity,
                                            child: ElevatedButton(
                                              onPressed: () {
                                                setState(() {
                                                  searchedParcels.clear();

                                                  final query = searchTextController.text.trim().toLowerCase();

                                                  if (query.isNotEmpty) {
                                                    for (var parcel in parcels) {
                                                      final searchText =
                                                      "${parcel.recipientName} ${parcel.recipientPhone}".toLowerCase();

                                                      if (searchText.contains(query)) {
                                                        searchedParcels.add(parcel);
                                                      }
                                                    }

                                                    noDataFound = searchedParcels.isEmpty;
                                                  } else {
                                                    noDataFound = false;
                                                  }
                                                });
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: UIColors.primaryColor,
                                              ),
                                              child: const Text("Search"),
                                            ),
                                          ),

                                        ],
                                      ),
                                    ),
                              SizedBox(
                                height: 10,
                              ),
                              // searchedParcels.length == 0
                              //     ? ListView.builder(
                              //         shrinkWrap: true,
                              //         physics: NeverScrollableScrollPhysics(),
                              //         itemCount: parcels.length,
                              //         itemBuilder:
                              //             (BuildContext context, int index) {
                              //           startFrom = parcels.length;
                              //           return parcelItem(parcels[index]);
                              //         },
                              //       )
                              //     : ListView.builder(
                              //         shrinkWrap: true,
                              //         physics: NeverScrollableScrollPhysics(),
                              //         itemCount: searchedParcels.length,
                              //         itemBuilder:
                              //             (BuildContext context, int index) {
                              //           // startFrom = parcels.length;
                              //           return parcelItem(
                              //             searchedParcels[index],
                              //           );
                              //         },
                              //       ),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: searchedParcels.isNotEmpty || searchTextController.text.isNotEmpty || noDataFound
                                    ? (noDataFound ? 1 : searchedParcels.length) // Show "No data found" or search results
                                    : parcels.length, // Otherwise, show all parcels initially
                                itemBuilder: (BuildContext context, int index) {
                                  if (noDataFound) {
                                    // If no data found, show the "No data found" message
                                    return Center(
                                      child: Text(
                                        'No data found',
                                        style: TextStyle(fontSize: 18, color: Colors.grey),
                                      ),
                                    );
                                  }

                                  // Otherwise, display the parcel item (either from searchedParcels or parcels)
                                  return parcelItem(searchedParcels.isNotEmpty
                                      ? searchedParcels[index]
                                      : parcels[index]);
                                },
                              ),

                              if (isLoading)
                                Center(
                                  child: CircularProgressIndicator(),
                                )
                            ],
                          )),
                    ),
        ));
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
              Align(alignment: Alignment.centerLeft,
                child: Column(crossAxisAlignment:CrossAxisAlignment.start ,
                
                  children: [
                    Text(
                      GetStorage().read(item.status.toString()),
                      style:
                          TextStyle(fontSize: 16, color: UIColors.primaryColor),
                    ),
                    Text(
                      item.createdAt??'',
                      style: TextStyle(fontSize: 15),
                    )
                  ],
                ),
              ),
              SizedBox(height: 5,),
              SizedBox(height: 35,
              child: ListView.builder(
                shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  itemCount: item.lots?.length??0,
                  itemBuilder: (context,indexs){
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

  ///------- old code date wise search start---------///
  // searchParcelsByDate() async {
  //   var newDateRange = await showDateRangePicker(
  //     context: context,
  //     firstDate: DateTime(1950),
  //     lastDate: DateTime.now(),
  //   );
  //   log(newDateRange.toString());
  //   searchedParcels.clear();
  //   setState(() {});
  //   for (var i = 0; i < parcels.length; i++) {
  //     if (parcels[i].createdAt != null || parcels[i].createdAt != "") {
  //       if (DateTime.parse(parcels[i].createdAt.toString()).isAfter(
  //             newDateRange.start.subtract(Duration(days: 1)),
  //           ) &&
  //           DateTime.parse(parcels[i].createdAt.toString()).isBefore(
  //             newDateRange.end.add(Duration(days: 1)),
  //           )) {
  //         log("parcel found");
  //         searchedParcels.add(parcels[i]);
  //       } else {
  //         setState(() {
  //           searchedParcels.clear();
  //         });
  //         log("parcel not found");
  //       }
  //     }
  //   }
  //
  //   setState(() {});
  // }

  // Add this function to filter parcels by date
  ///------- old code date wise search end---------///

  ///------- old code date wise search start---------///

  /// search parcel particular date
  /// Search parcels by a single date
  void searchParcelsByDate(DateTime selectedDate) {
    log('Performing time search');

    searchedParcels.clear();

    for (var parcel in parcels) {
      final createdAt = parcel.createdAt;
      if (createdAt != null && createdAt.isNotEmpty) {
        try {
          final parcelDate = DateTime.parse(createdAt);
          if (parcelDate.year == selectedDate.year &&
              parcelDate.month == selectedDate.month &&
              parcelDate.day == selectedDate.day) {
            searchedParcels.add(parcel);
          }
        } catch (e) {
          log("Error parsing date for parcel: $createdAt");
        }
      }
    }

    noDataFound = searchedParcels.isEmpty;
    setState(() {});
  }

  /// Search parcels within a date range (inclusive)
  void searchParcelsByDateRange(DateTime startDate, DateTime endDate) {
    log('Performing date range search');

    searchedParcels.clear();

    // Normalize start and end dates
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);

    for (var parcel in parcels) {
      final createdAt = parcel.createdAt;
      if (createdAt != null && createdAt.isNotEmpty) {
        try {
          final parcelDate = DateTime.parse(createdAt);

          if (!parcelDate.isBefore(start) && !parcelDate.isAfter(end)) {
            searchedParcels.add(parcel);
          }
        } catch (e) {
          log("Error parsing date for parcel: $createdAt");
        }
      }
    }

    noDataFound = searchedParcels.isEmpty;
    setState(() {});
  }

  ///for showing date range
  Future<void> showDateRange() async {
    DateTimeRange<DateTime>? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      DateTime startDate = picked.start;
      DateTime endDate = picked.end;
      searchedParcels.clear();
      // if (startDate == endDate) {
      //   searchParcelsByDate(startDate);
      // } else {
        searchParcelsByDateRange(startDate, endDate);
      // }
    }
  }

  ///------- old code date wise search start---------///
}

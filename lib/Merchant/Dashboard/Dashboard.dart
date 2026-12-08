/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com;
Description: QuickTech IT maintain standard quality for Website and Creative Design
*/

import 'dart:async';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:percelo_merchant/Merchant/Dashboard/news/quick_tech_news_screen.dart';
import 'package:percelo_merchant/Merchant/Dashboard/pricing/pricingPage.dart';
import 'package:percelo_merchant/Merchant/Dashboard/widget/custom_card_widget.dart';
import 'package:percelo_merchant/Merchant/Dashboard/widget/custom_dialogue.dart';
import 'package:percelo_merchant/Merchant/Dashboard/widget/dashboard_ui.dart';
import '../../GlobalUtils/UI_Colors.dart';
import '../../Models/MerchantDashboardModel.dart';
import '../../Models/MerchantModel.dart';
import '../../Network/MerchantNetwork.dart';
import '../../responsive_flutter.dart';
import '../Utils/MerchantBottomBar.dart';
import '../Utils/quick_tech_exit_dialog.dart';
import '../controller/quick_tech_parcel_controller.dart';
import '../notification/quick_tech_notification_screen.dart';
import 'balance/balance.dart';
import 'balance/balance_controller.dart';
import 'balance/balance_details_page.dart';
import 'coverages/coveragesPage.dart';

class QuickTechIT_Dashboard extends StatefulWidget {
  const QuickTechIT_Dashboard({super.key});

  @override
  QuickTechIT_DashboardState createState() => QuickTechIT_DashboardState();
}

class QuickTechIT_DashboardState extends State<QuickTechIT_Dashboard> {
  MerchantDashboardModel? dashboardModel;
  final BalanceController balanceController = Get.put(BalanceController());
  bool isData = true;
  bool filterVisible = false;
  bool isLoading = false;
  final parcelController = Get.put(QuickTechParcelController());
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  MerchantModel? userData;

  List<String> sliderImageUrls = [];
  bool isSliderLoading = true;

  @override
  void initState() {
    super.initState();
    getData();
    //balanceController.getMerchantBalance();
    MerchantNetwork().getUserData().then((value) {
      if (mounted) {
        setState(() {
          userData = value;
        });
      }
    });
    fetchSliderImages();
  }

  Future<void> fetchSliderImages() async {
    setState(() {
      isSliderLoading = true;
    });
    final images = await MerchantNetwork().fetchSliderImages();
    setState(() {
      sliderImageUrls = images;
      isSliderLoading = false;
    });
  }

  Future<void> getData() async {
    if (isLoading) return;

    setState(() => isLoading = true);

    final value = await MerchantNetwork().getMerchantDashboardData(
      type: parcelController.selectedFilterValue.value,
      startDate: parcelController.selectedFromDate.value != null
          ? DateFormat('yyyy-MM-dd').format(parcelController.selectedFromDate.value!)
          : '',
      endDate: parcelController.selectedToDate.value != null
          ? DateFormat('yyyy-MM-dd').format(parcelController.selectedToDate.value!)
          : '',
    );

    if (mounted) {
      setState(() {
        dashboardModel = value;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        bool shouldExit = await QuickTechExitDialog.show(context);

        if (shouldExit) {
          SystemNavigator.pop();
        }
        },
      child: Scaffold(
        key: scaffoldKey,
        drawer: Drawer(
          backgroundColor: UIColors.primaryColor.withOpacity(0.95),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🔹 Header with dynamic data
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 16),
                  decoration: BoxDecoration(
                    color: UIColors.primaryColor,
                    borderRadius: const BorderRadius.only(
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CircleAvatar(
                        radius: 35,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.person, size: 40, color: Colors.grey),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: userData == null
                            ? const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                            : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (userData!.companyName != null &&
                                userData!.companyName!.isNotEmpty) ...[
                              Text(
                                userData!.companyName!,
                                style: TextStyle(
                                  fontSize: ResponsiveFlutter.of(context)
                                      .fontSize(2.2),
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                            Text(
                              "ID: ${userData?.id}",
                              style: TextStyle(
                                fontSize:
                                ResponsiveFlutter.of(context).fontSize(2.2),
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // 🔹 Navigation items
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      _drawerItem(
                        icon: Icons.home,
                        title: "Home",
                        onTap: () => Get.offAndToNamed('/merchant/home'),
                      ),
                      _drawerItem(
                        icon: Icons.newspaper,
                        title: "News",
                        onTap: () => Get.to(() => QuickTechNewsScreen()),
                      ),
                      _drawerItem(
                        icon: Icons.add_box,
                        title: "Create Parcel",
                        onTap: () => Get.toNamed('/merchant/parcel/new'),
                      ),
                      _drawerItem(
                        icon: Icons.notifications,
                        title: "Notification",
                        onTap: () => Get.to(() => const NotificationScreen()),
                      ),
                      _drawerItem(
                        icon: Icons.person,
                        title: "Profile",
                        onTap: () => Get.offAndToNamed('/merchant/profile'),
                      ),
                    ],
                  ),
                ),

                const Divider(
                  color: Colors.white24,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                ),

                // 🔹 Logout Button (using your custom button)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: QuickTechCustomButton(
                    onTab: () {
                      MerchantNetwork().logout();
                    },
                    color: Colors.redAccent,
                    title: 'Logout',
                  ),
                ),
              ],
            ),
          ),
        ),


        backgroundColor: UIColors.pageBackground,
        bottomNavigationBar: MerchantBottomBar(),
        body: RefreshIndicator(
          onRefresh: () async {
            isData = true;
            await getData();
          },
          child: SafeArea(
            child: dashboardModel == null
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(5, 0, 5, 10),
              child: Column(
                children: [

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [GestureDetector(
                          onTap: () {
                            scaffoldKey.currentState?.openDrawer();
                          },
                          child: Icon(
                            Icons.menu,
                            color: UIColors.blackColor,
                          )),

                        Image.asset('assets/images/logobg.png', height: 55, fit: BoxFit.cover,width: 80,),
                        SizedBox(
                            width: 190,
                            child: const AnimationToShowBalance()),
                      ],
                    ),
                  ),
                  const Divider(color: Colors.grey),
                  const SizedBox(height: 5),
                  isSliderLoading
                      ? const SizedBox(
                          height: 160,
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : (sliderImageUrls.isEmpty
                          ? SizedBox(
                              height: 160,
                              child: Center(
                                child: Text('No banners available', style: TextStyle(color: Colors.grey)),
                              ),
                            )
                          : CarouselSlider(
                              options: CarouselOptions(
                                height: 160.0,
                                viewportFraction: 1.0,
                                autoPlay: true,
                                autoPlayInterval: const Duration(seconds: 4),
                                autoPlayAnimationDuration: const Duration(milliseconds: 1000),
                                enableInfiniteScroll: true,
                              ),
                              items: sliderImageUrls.map((url) {
                                return Builder(
                                  builder: (BuildContext context) {
                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        width: MediaQuery.of(context).size.width,
                                        color: Colors.grey,
                                        child: Image.network(
                                          url,
                                          fit: BoxFit.fill,
                                          width: Get.width,
                                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 60, color: Colors.white),
                                          loadingBuilder: (context, child, loadingProgress) {
                                            if (loadingProgress == null) return child;
                                            return const Center(child: CircularProgressIndicator());
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }).toList(),
                            )
                        ),

                  const SizedBox(height: 10),
                  // Service Row
                  Text(
                    "Services",
                    style: TextStyle(fontWeight: FontWeight.w500, color: UIColors.blackColor, fontSize: 17),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        customCardWidget(
                            ontap: () => Get.toNamed('/merchant/parcel/new'),
                            title: "Add\nParcel",
                            image: "assets/images/new/add_parcel7.png"),
                        customCardWidget(
                            ontap: () async => await customDialogue(context),
                            title: "Pickup Request",
                            image: "assets/images/new/pickup_request.png"),
                        customCardWidget(
                            ontap: () => Get.offAndToNamed('/merchant/parcel/track'),
                            title: "Track Parcel",
                            image: "assets/images/new/track_parcel12.png"),
                        customCardWidget(
                            ontap: () => Get.to(() => DashBoardUi()),
                            title: "Dash Board",
                            image: "assets/images/new/dashboard5.png"),
                      ],
                    ),
                  ),
                  const SizedBox(height: 5),
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          customCardWidget(
                              ontap: () => Get.toNamed('/merchant/parcel/list'),
                              title: "Parcel",
                              image: "assets/images/box.png"),
                          customCardWidget(
                              ontap: () => Get.to(() =>  BalanceDetails()),
                              title: "Balance",
                              image: "assets/images/new/balance.png"),
                          customCardWidget(
                              ontap: () => Get.toNamed('/merchant/payments'),
                              title: "Payment",
                              image: "assets/images/new/payment6.png"),
                          customCardWidget(
                              ontap: () => Get.to(()=>CoveragesPage()),
                              title: "Coverages",
                              image: "assets/images/new/coverage_area2.png"),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          customCardWidget(
                              ontap: () => Get.toNamed('/merchant/pickup/list'),
                              title: "Pickup",
                              image: "assets/images/distribution.png"),
                          customCardWidget(
                              ontap: () => Get.offAndToNamed('/merchant/support'),
                              title: "Support",
                              image: "assets/images/new/support1.png"),
                          customCardWidget(
                              ontap: () => Get.offAndToNamed('/merchant/settings'),
                              title: "Settings",
                              image: "assets/images/gear.png"),
                          customCardWidget(
                              ontap: () => Get.to(()=>PricingPage()),
                              title: "Pricing",
                              image: "assets/images/new/pricing9.png"),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      horizontalTitleGap: 10,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      onTap: onTap,
      hoverColor: Colors.white12,
      splashColor: Colors.white24,
    );
  }

}

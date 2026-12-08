import 'package:percelo_merchant/GlobalUtils/UI_Colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:percelo_merchant/Merchant/Dashboard/news/quick_tech_news_screen.dart';
import 'package:percelo_merchant/Merchant/controller/quick_tech_news_contorller.dart';
import 'package:percelo_merchant/Merchant/notification/quick_tech_notification_screen.dart';
import '../../responsive_flutter.dart';

class MerchantBottomBar extends StatefulWidget {
  const MerchantBottomBar({super.key});

  @override
  MerchantBottomBarState createState() => MerchantBottomBarState();
}

class MerchantBottomBarState extends State<MerchantBottomBar> {
  final newsController = Get.put(QuickTechNewsController());
  @override
  Widget build(BuildContext context) {
    final rf = ResponsiveFlutter.of(context);

    double iconSize = rf.wp(7);
    double textSize = rf.fontSize(1.3);
    double barHeight = rf.hp(9);

    return Container(
      color: Colors.transparent,
      height: barHeight,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: SizedBox(
          height: rf.hp(10),
          width: rf.wp(15),
          child: FloatingActionButton(
            backgroundColor: Colors.transparent,
            elevation: 10,
            onPressed: () => Get.toNamed('/merchant/parcel/new'),
            child: Container(
              height: rf.hp(8),
              width: rf.wp(14),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: UIColors.primaryColor,
              ),
              child: Icon(Icons.add, size: rf.wp(8), color: Colors.white),
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: BottomAppBar(
            shape: const CircularNotchedRectangle(),
            color: UIColors.primaryColor,
            child: SizedBox(
              height: barHeight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _bottomBarItem(
                    icon: Icons.home,
                    label: 'Home',
                    iconSize: iconSize,
                    textSize: textSize,
                    onTap: () => Get.toNamed('/merchant/home'),
                  ),
                  _bottomBarItem(
                    icon: Icons.newspaper,
                    label: 'News',
                    iconSize: iconSize,
                    textSize: textSize,
                    onTap: () {
                        Get.to(()=>QuickTechNewsScreen());
                    }
                  ),
                  _bottomBarItem(
                    icon: Icons.home,
                    label: 'Create Parcel',
                    iconSize: iconSize,
                    textSize: textSize,
                    transparentIcon: true,
                    onTap: () => Get.toNamed('/merchant/parcel/new'),
                  ),
                  _bottomBarItem(
                    icon: Icons.notifications,
                    label: 'Notification',
                    iconSize: iconSize,
                    textSize: textSize,
                    onTap: () => Get.to(() => const NotificationScreen()),
                  ),
                  _bottomBarItem(
                    icon: Icons.person,
                    label: 'Profile',
                    iconSize: iconSize,
                    textSize: textSize,
                    onTap: () => Get.offAndToNamed('/merchant/profile'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bottomBarItem({
    required IconData icon,
    required String label,
    required double iconSize,
    required double textSize,
    required VoidCallback onTap,
    bool transparentIcon = false,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: transparentIcon ? Colors.transparent : Colors.white,
              size: iconSize,
            ),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: textSize,
                height: 1.2,
              ),
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              maxLines: 1, // ensures "Notification" stays in one line
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

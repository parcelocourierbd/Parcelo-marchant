import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:percelo_merchant/Merchant/controller/quick_tech_news_contorller.dart';
import '../../../GlobalUtils/UI_Colors.dart';
import '../../Utils/MerchantBottomBar.dart';
import '../../Utils/quick_tech_exit_dialog.dart';

class QuickTechNewsScreen extends StatefulWidget {
  const QuickTechNewsScreen({super.key});

  @override
  State<QuickTechNewsScreen> createState() => _QuickTechNewsScreenState();
}

class _QuickTechNewsScreenState extends State<QuickTechNewsScreen> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  final newsController = Get.put(QuickTechNewsController());
@override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      newsController.getNewsData();
    });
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
        appBar: AppBar(
          leading: GestureDetector(
              onTap: (){
                Navigator.pop(context);
              },
              child: Icon(Icons.arrow_back,color: Colors.white,)),
          title: const Text(
            "News",
            style: TextStyle(fontWeight: FontWeight.bold,color: Colors.white),
          ),
          backgroundColor: UIColors.primaryColor,
          elevation: 0,
          centerTitle: true,
        ),
        key: scaffoldKey,
        backgroundColor: UIColors.pageBackground,
        bottomNavigationBar: MerchantBottomBar(),
        body: SafeArea(
          child: Obx(() {
            final newsList = newsController.newsData.value.notices ?? [];
            if (newsController.isLoading.value == true) {
              return const Center(child: CircularProgressIndicator());
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: newsList.length,
              itemBuilder: (context, index) {
                final item = newsList[index];
                DateTime? createdAt = DateTime.tryParse(item.createdAt ?? '');
                String formattedDate = createdAt != null
                    ? DateFormat('yyyy-MM-dd').format(createdAt)
                    : '';
                String formattedTime = createdAt != null
                    ? DateFormat('HH:mm:ss').format(createdAt)
                    : '';

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title ?? '',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$formattedDate   $formattedTime',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton(
                          onPressed: () {
                            Get.defaultDialog(
                              title: item.title ?? '',
                              content: SingleChildScrollView(
                                child: Text(
                                  item.text ?? '',
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                              confirm: QuickTechCustomButton(
                                onTab: () => Get.back(),
                                color: UIColors.primaryColor,
                                title: 'বন্ধ করুন',
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: UIColors.primaryColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 10,
                            ),
                          ),
                          child: Text(
                            'আরও পড়ুন',
                            style: TextStyle(
                              color: UIColors.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }),
        ),
      ),
    );
  }
}

class QuickTechCustomButton extends StatelessWidget {
  final VoidCallback onTab;
  final Color color;
  final String title;
  final bool outlined;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  const QuickTechCustomButton({
    super.key,
    required this.onTab,
    required this.color,
    required this.title,
    this.outlined = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    this.borderRadius = 30.0,
  });

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return OutlinedButton(
        onPressed: onTab,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: color),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          padding: padding,
        ),
        child: Text(
          title,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return ElevatedButton(
      onPressed: onTab,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        padding: padding,
        elevation: 0,
      ),
      child: Text(
        title,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
    );
  }
}

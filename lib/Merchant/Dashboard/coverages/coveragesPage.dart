
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:percelo_merchant/GlobalUtils/UI_Colors.dart';
import '../../../GlobalUtils/custom_loader.dart';
import '../../Utils/kText.dart';
import 'controller/coverages_controller.dart';

class CoveragesPage extends StatelessWidget {
  final CoveragesController coveragesController = Get.put(CoveragesController());
  final TextEditingController searchController = TextEditingController();

  CoveragesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: Icon(Icons.arrow_back, color: UIColors.primaryColor),
        ),
        title: KText(
          text: 'Coverages',
          color: UIColors.primaryColor,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🗺️ Coverage List
            Expanded(
              child: Obx(() {
                if (coveragesController.isLoading.value) {
                  return const CustomLoader(UIColors.primaryColor);
                } else if (coveragesController.coverageList.isEmpty) {
                  return const Center(
                    child: KText(
                      text: 'No coverage area found',
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  );
                } else {
                  final filteredList = coveragesController.coverageList.where((coverage) {
                    final query = searchController.text.toLowerCase();
                    return coverage.area?.toLowerCase().contains(query) == true ||
                        coverage.district?.toLowerCase().contains(query) == true;
                  }).toList();

                  return ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final area = filteredList[index];

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: UIColors.primaryColor),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            title: KText(
                              text: "${area.area}, ${area.district}",
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            subtitle: KText(
                              text: "Post Code: ${area.postCode ?? '-'}",
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }
              }),
            ),
          ],
        ),
      ),
    );
  }
}

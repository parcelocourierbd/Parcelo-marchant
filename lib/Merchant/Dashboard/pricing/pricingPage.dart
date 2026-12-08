import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:percelo_merchant/Network/MerchantNetwork.dart';
import '../../../GlobalUtils/UI_Colors.dart';
import '../../../GlobalUtils/custom_loader.dart';
import '../../Utils/kText.dart';
import '../widget/html_view.dart';
import 'controller/pricing_controller.dart';

class PricingPage extends StatelessWidget {
  final PricingController pricingController = Get.put(PricingController());

  PricingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: UIColors.primaryColor,
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const KText(
          text: 'Pricing',
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        centerTitle: true,
        elevation: 0,
      ),

      body: Obx(() {
        if (pricingController.isLoading.value) {
          return const Center(
            child: CustomLoader(UIColors.primaryColor),
          );
        }

        if (pricingController.pricesList.isEmpty) {
          return const Center(
            child: KText(
              text: 'No pricing data available',
              fontSize: 16,
              color: Colors.grey,
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: pricingController.pricesList.length,
          itemBuilder: (context, index) {
            final item = pricingController.pricesList[index];
            return customPricing(
              title: item.name,
              price: item.price,
              text: item.text,
              image: item.image,
            );
          },
        );
      }),
    );
  }

  Widget customPricing({
    String? title,
    String? price,
    String? text,
    String? image,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (image != null && image.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  '${MerchantNetwork.rootUrl}$image',
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 12),

           Row(
             mainAxisAlignment: MainAxisAlignment.spaceBetween,
             children: [
             if (title != null)
               KText(
                 text: title,
                 fontWeight: FontWeight.bold,
                 fontSize: 18,
               ),
             if (price != null)
               Padding(
                 padding: const EdgeInsets.symmetric(vertical: 4),
                 child: KText(
                   text: '৳ $price',
                   fontSize: 16,
                   color: UIColors.primaryColor,
                   fontWeight: FontWeight.w600,
                 ),
               ),
           ],),
            if (text != null)
              HTMLView(htmlData: text),
          ],
        ),
      ),
    );
  }
}

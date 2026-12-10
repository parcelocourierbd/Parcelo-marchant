import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:percelo_merchant/Network/MerchantNetwork.dart';

import '../../../design/app_theme.dart';
import '../../../design/widgets.dart';
import '../widget/html_view.dart';
import 'controller/pricing_controller.dart';

class PricingPage extends StatelessWidget {
  final PricingController pricingController = Get.put(PricingController());

  PricingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.bg,
      appBar: AppBar(
        backgroundColor: AppTokens.primary,
        foregroundColor: Colors.white,
        title: const Text('Pricing', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Obx(() {
        if (pricingController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (pricingController.pricesList.isEmpty) {
          return const EmptyState(icon: Icons.sell_outlined, message: 'No pricing data available');
        }
        return ListView.separated(
          padding: const EdgeInsets.all(AppTokens.gap),
          itemCount: pricingController.pricesList.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final item = pricingController.pricesList[i];
            return _plan(title: item.name, price: item.price, text: item.text, image: item.image);
          },
        );
      }),
    );
  }

  Widget _plan({String? title, String? price, String? text, String? image}) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (image != null && image.isNotEmpty)
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTokens.radius)),
            child: Image.network(
              '${MerchantNetwork.rootUrl}$image',
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(title ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              if (price != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTokens.primarySoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('৳ $price',
                      style: const TextStyle(
                          color: AppTokens.primaryDark, fontWeight: FontWeight.w800, fontSize: 16)),
                ),
            ]),
            if (text != null && text.isNotEmpty) ...[
              const SizedBox(height: 8),
              HTMLView(htmlData: text),
            ],
          ]),
        ),
      ]),
    );
  }
}

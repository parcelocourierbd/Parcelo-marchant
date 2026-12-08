import 'package:get/get.dart';
import '../../../../Network/MerchantNetwork.dart';
import '../../../../Network/base_client.dart';
import '../model/quick_tech_pricing_model.dart';

class PricingController extends GetxController {
  var isLoading = false.obs;

  var pricingModel = QuickTechPricingModel(prices: []).obs;
  var pricesList = <Prices>[].obs;

  @override
  void onInit() {
    getPrices();
    super.onInit();
  }

  void getPrices() async {
    try {
      isLoading(true);
      var client = BaseClient();

      dynamic responseBody = await BaseClient.handleResponse(
        await client.getRequest(api: '${MerchantNetwork.rootUrl}api/charges'),
      );

      if (responseBody != null) {
        pricesList.clear();

        pricingModel.value = QuickTechPricingModel.fromJson(responseBody);

        pricesList.addAll(pricingModel.value.prices ?? []);

        isLoading(false);
      } else {
        throw 'Unable to load data!';
      }
    } catch (e) {
      // Optionally: handle errors or show a snackbar
    } finally {
      isLoading(false);
    }
  }
}

import 'package:get/get.dart';
import '../../../../Network/MerchantNetwork.dart';
import '../../../../Network/base_client.dart';
import '../model/quick_tech_coverage_model.dart';

class CoveragesController extends GetxController {
  var isLoading = false.obs;

  var coverages = QuickTechCoverageModel().obs;
  var coverageList = <CoverageArea>[].obs;

  @override
  void onInit() {
    super.onInit();
    getCoveragesArea();
  }

  void getCoveragesArea() async {
    try {
      isLoading(true);
      var client = BaseClient();

      var responseBody = await BaseClient.handleResponse(
        await client.getRequest(api: '${MerchantNetwork.rootUrl}api/covarage/list'),
      );

      if (responseBody != null) {
        coverages.value = QuickTechCoverageModel.fromJson(responseBody);

        // Safely extract list of CoverageArea
        coverageList.clear();
        coverageList.addAll(coverages.value.data?.data ?? []);

      } else {
        throw 'Unable to load data!';
      }
    } catch (e) {
      // kSnackBar(message: e.toString(), bgColor: failedColor);
      print('Error loading coverages: $e');
    } finally {
      isLoading(false);
    }
  }
}

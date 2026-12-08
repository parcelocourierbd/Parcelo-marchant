import 'package:get/get.dart';

class QuickTechRegistrationController extends GetxController{
  var selectedAccountTypeName = ''.obs;
  RxInt selectedAccountId = RxInt(0);

  RxBool isShowPassword = RxBool(false);
}
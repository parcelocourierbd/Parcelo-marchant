/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com;
Description: QuickTech IT maintain standard quality for Website and Creative Design
*/

import 'package:animated_widgets/widgets/scale_animated.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:percelo_merchant/GlobalUtils/Decoration.dart';
import 'package:percelo_merchant/GlobalUtils/UI_Colors.dart';
import 'package:percelo_merchant/Merchant/Utils/MerchantBottomBar.dart';
import 'package:percelo_merchant/Models/MerchantModel.dart';
import 'package:percelo_merchant/Models/NearestZoneModel.dart';
import 'package:percelo_merchant/Network/MerchantNetwork.dart';
import '../../responsive_flutter.dart';
import '../Parcel/models/get_area_model.dart';
import '../Parcel/models/quick_tech_all_district_response.dart';
import '../Parcel/services/get_are_service.dart';
import '../controller/quick_tech_parcel_controller.dart';

// ignore: camel_case_types
class QuickTechIT_Setting extends StatefulWidget {
  const QuickTechIT_Setting({super.key});

  @override
  QuickTechIT_SettingState createState() => QuickTechIT_SettingState();
}

// ignore: camel_case_types
class QuickTechIT_SettingState extends State<QuickTechIT_Setting> {
  bool companyInformation = true,
      ownerInformation = false,
      pickupMethod = false,
      paymentMethod = false,
      bankAccount = false,
      otherAccount = false;

  TextEditingController phoneController = TextEditingController();
  TextEditingController pickupAddressController = TextEditingController();
  TextEditingController bankNameController = TextEditingController();
  TextEditingController branchController = TextEditingController();
  TextEditingController holderNameController = TextEditingController();
  TextEditingController bankAcNoController = TextEditingController();
  TextEditingController bkashController = TextEditingController();
  TextEditingController rocketController = TextEditingController();
  TextEditingController nogodController = TextEditingController();
  TextEditingController routingController = TextEditingController();

  List<String> pickupPreference = ['As Per Request', 'Daily'];
  int _selectedPickupPreference = 0;
  final parcelController = Get.put(QuickTechParcelController());
  List<String> defaultPayment = ['Bank', 'Bkash', 'Rocket', 'Nogod'];
  int _selectedDefaultPayment = 0;

  List<String> withdrawal = ['As Per Request', 'Daily', 'Weekly'];
  int _selectedWithdrawal = 0;

  MerchantModel? userData;

  List<NearestZoneModel> nearestZone = [];
  int _selectedNearestZone = 0;

  List<AreaList> areaList = [];

  @override
  void initState() {
    getData();
    super.initState();
  }

  getData() {
    MerchantNetwork().getUserData().then((value) {
      setState(() {
        userData = value;

        phoneController.text = userData?.phoneNumber ?? "";
        pickupAddressController.text = userData?.pickLocation ?? "";
        bankNameController.text = userData?.nameOfBank ?? "";
        branchController.text = userData?.bankBranch ?? "";
        holderNameController.text = userData?.bankAcHolder ?? "";
        bankAcNoController.text = userData?.bankAcNo?.toString() ?? "";
        bkashController.text = userData?.bkashNumber != null ? "0${userData!.bkashNumber}" : "";
        rocketController.text = userData?.roketNumber != null ? "0${userData!.roketNumber}" : "";
        nogodController.text = userData?.nogodNumber != null ? "0${userData!.nogodNumber}" : "";

        _selectedDefaultPayment = userData?.paymentMethod != null ? (userData!.paymentMethod! - 1) : 0;
        _selectedPickupPreference = userData?.pickupPreference != null ? (userData!.pickupPreference! - 1) : 0;
        _selectedWithdrawal = userData?.withdrawal != null ? (userData!.withdrawal! - 1) : 0;
        _selectedNearestZone = userData?.nearestZone ?? 0;
      });
    });

    MerchantNetwork().getNearestZones().then((value) {
      setState(() {
        nearestZone = value;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
        elevation: 0,
        backgroundColor: UIColors.primaryColor,
        iconTheme: const IconThemeData(color: Colors.black),
        automaticallyImplyLeading: false,
        title: const Text(
          "Settings",
          style: TextStyle(color: Colors.white),
        ),
      ),
      backgroundColor: UIColors.pageBackground,
      bottomNavigationBar: MerchantBottomBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            // Company Information Section
            _buildSectionButton(
              'Company information',
              0,
            ),
            companyInformation
                ? _buildAnimatedSection(companyInformationWidget())
                : const Divider(),

            // Owner Information Section
            _buildSectionButton(
              'Owner information',
              1,
            ),
            ownerInformation
                ? _buildAnimatedSection(ownerInformationWidget())
                : const Divider(),

            // Pickup Method Section
            _buildSectionButton(
              'Pickup method',
              2,
            ),
            pickupMethod
                ? _buildAnimatedSection(pickupMethodWidget())
                : const Divider(),

            // Payment Method Section
            _buildSectionButton(
              'Payment method',
              3,
            ),
            paymentMethod
                ? _buildAnimatedSection(paymentMethodWidget())
                : const Divider(),

            // Bank Account Section
            _buildSectionButton(
              'Bank Account',
              4,
            ),
            bankAccount
                ? _buildAnimatedSection(bankAccountWidget())
                : const Divider(),

            // Other Account Section
            _buildSectionButton(
              'Another account',
              5,
            ),
            otherAccount
                ? _buildAnimatedSection(otherAccountWidget())
                : const Divider(),

            const SizedBox(height: 70),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionButton(String title, int index) {
    return SizedBox(
      width: Get.width,
      child: TextButton(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all(UIColors.titleColor),
          padding: WidgetStateProperty.all(const EdgeInsets.all(15)),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(0.0),
            ),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: ResponsiveFlutter.of(context).fontSize(2.3),
            color: Colors.white,
          ),
        ),
        onPressed: () {
          pageChange(index);
        },
      ),
    );
  }

  Widget _buildAnimatedSection(Widget child) {
    return ScaleAnimatedWidget.tween(
      enabled: true,
      duration: const Duration(milliseconds: 300),
      scaleDisabled: 0.3,
      scaleEnabled: 1,
      child: child,
    );
  }

  void pageChange(int index) {
    if (index == 4) {
      parcelController.getBankData();
    } else if (index == 2) {
      parcelController.getAllDistrict();
    }

    setState(() {
      companyInformation = index == 0;
      ownerInformation = index == 1;
      pickupMethod = index == 2;
      paymentMethod = index == 3;
      bankAccount = index == 4;
      otherAccount = index == 5;
    });
  }

  Widget companyInformationWidget() {
    return Container(
      width: Get.width,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      color: Colors.white,
      child: Column(
        children: [
          Text(
            'Trade information',
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(2.5),
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            'Company Name',
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            userData?.companyName ?? "",
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget ownerInformationWidget() {
    return Container(
      width: Get.width,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: Get.width,
            child: Text(
              'Owner information',
              style: TextStyle(
                fontSize: ResponsiveFlutter.of(context).fontSize(2.5),
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Name',
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          Text(
            userData?.firstName ?? "",
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
              color: UIColors.blackColor,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: Get.width,
            child: Text(
              "Mobile",
              style: TextStyle(
                color: UIColors.blackColor,
                fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
              ),
              textAlign: TextAlign.left,
            ),
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: phoneController,
            validator: (phone) {
              if (phone?.isEmpty == true) {
                return 'Please enter Mobile Number';
              } else if (phone?.length != 11) {
                return 'Mobile Number must be of 11 digit';
              } else {
                return null;
              }
            },
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 2.0),
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Email',
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          Text(
            userData?.emailAddress ?? "",
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
              color: UIColors.blackColor,
            ),
          ),
          const SizedBox(height: 30),
          Container(
            width: Get.width,
            decoration: CustomDecoration().buttonDecoration(),
            child: TextButton(
              style: ButtonStyle(
                padding: WidgetStateProperty.all(const EdgeInsets.all(8.0)),
              ),
              onPressed: () {
                updateData();
              },
              child: Text(
                "Update",
                style: TextStyle(
                  fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget pickupMethodWidget() {
    return Container(
      width: Get.width,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: Get.width,
            child: Text(
              'Pickup method',
              style: TextStyle(
                fontSize: ResponsiveFlutter.of(context).fontSize(2.5),
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Pick up address',
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: pickupAddressController,
            keyboardType: TextInputType.multiline,
            maxLines: null,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 2.0),
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'District',
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          Container(
            height: 45,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: UIColors.primaryColor),
            ),
            child: DropdownButtonHideUnderline(
              child: Obx(() => DropdownButton<String>(
                value: parcelController.selectDistrict.value == 'Select'
                    ? null
                    : parcelController.selectDistrict.value,
                hint: const Text('Select District'),
                icon: const Icon(Icons.arrow_drop_down),
                isExpanded: true,
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    final selectedDistrict = parcelController.allDistrictData.firstWhere(
                          (element) => element.name == newValue,
                      orElse: () => QuickTechAllDistrictResponse(id: 0, name: 'Unknown'),
                    );
                    parcelController.selectDistrict.value = selectedDistrict.name ?? '';
                    parcelController.selectedDistrictId.value = selectedDistrict.id ?? 0;
                    parcelController.selectArea.value = 'Select';
                    getAreaList();
                  }
                },
                items: parcelController.allDistrictData.map<DropdownMenuItem<String>>((district) {
                  return DropdownMenuItem<String>(
                    value: district.name,
                    child: Text(district.name ?? ''),
                  );
                }).toList(),
              )),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Area',
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          Container(
            height: 45,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: UIColors.primaryColor),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: areaList.isEmpty ? null : (parcelController.selectArea.value == 'Select' ? null : parcelController.selectArea.value),
                hint: const Text('Select Area'),
                icon: const Icon(Icons.arrow_drop_down),
                isExpanded: true,
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    final selectedArea = areaList.firstWhere(
                          (element) => element.name == newValue,
                      orElse: () => areaList.first,
                    );
                    parcelController.selectArea.value = selectedArea.name ?? '';
                    parcelController.selectedAreaId.value = selectedArea.id ?? 0;
                  }
                },
                items: areaList.map<DropdownMenuItem<String>>((area) {
                  return DropdownMenuItem<String>(
                    value: area.name,
                    child: Text(area.name ?? ''),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'pickup choice',
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          Container(
            width: Get.width,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              border: Border.all(color: UIColors.primaryColor),
              borderRadius: BorderRadius.circular(4),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _selectedPickupPreference,
                hint: Text(
                  'Please select',
                  style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    color: UIColors.blackColor.withValues(alpha: 0.8),
                  ),
                ),
                isExpanded: true,
                onChanged: (int? newValue) {
                  setState(() {
                    _selectedPickupPreference = newValue ?? 0;
                  });
                },
                items: pickupPreference.asMap().entries.map((entry) {
                  return DropdownMenuItem<int>(
                    value: entry.key,
                    child: Text(entry.value),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 30),
          Container(
            width: Get.width,
            decoration: CustomDecoration().buttonDecoration(),
            child: TextButton(
              style: ButtonStyle(
                padding: WidgetStateProperty.all(const EdgeInsets.all(8.0)),
              ),
              onPressed: () {
                updateData();
              },
              child: Text(
                'Update',
                style: TextStyle(
                  fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget paymentMethodWidget() {
    return Container(
      width: Get.width,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: Get.width,
            child: Text(
              'Payment method',
              style: TextStyle(
                fontSize: ResponsiveFlutter.of(context).fontSize(2.5),
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: Get.width,
            child: Text(
              'Default payment',
              style: TextStyle(
                color: UIColors.blackColor,
                fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
              ),
              textAlign: TextAlign.left,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: Get.width,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              border: Border.all(color: UIColors.primaryColor),
              borderRadius: BorderRadius.circular(4),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _selectedDefaultPayment,
                hint: Text(
                  'Please select',
                  style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    color: UIColors.blackColor.withValues(alpha: 0.8),
                  ),
                ),
                isExpanded: true,
                onChanged: (int? newValue) {
                  setState(() {
                    _selectedDefaultPayment = newValue ?? 0;
                  });
                },
                items: defaultPayment.asMap().entries.map((entry) {
                  return DropdownMenuItem<int>(
                    value: entry.key,
                    child: Text(entry.value),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'lifting',
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          Container(
            width: Get.width,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              border: Border.all(color: UIColors.primaryColor),
              borderRadius: BorderRadius.circular(4),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _selectedWithdrawal,
                hint: Text(
                  'Please select',
                  style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    color: UIColors.blackColor.withValues(alpha: 0.8),
                  ),
                ),
                isExpanded: true,
                onChanged: (int? newValue) {
                  setState(() {
                    _selectedWithdrawal = newValue ?? 0;
                  });
                },
                items: withdrawal.asMap().entries.map((entry) {
                  return DropdownMenuItem<int>(
                    value: entry.key,
                    child: Text(entry.value),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 30),
          Container(
            width: Get.width,
            decoration: CustomDecoration().buttonDecoration(),
            child: TextButton(
              style: ButtonStyle(
                padding: WidgetStateProperty.all(const EdgeInsets.all(8.0)),
              ),
              onPressed: () {
                updateData();
              },
              child: Text(
                'Update',
                style: TextStyle(
                  fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget bankAccountWidget() {
    return Container(
      width: Get.width,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: Get.width,
            child: Text(
              'bank account',
              style: TextStyle(
                fontSize: ResponsiveFlutter.of(context).fontSize(2.5),
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 10),
          Obx(() => parcelController.isLoading.value
              ? const Center(child: CircularProgressIndicator(color: UIColors.primaryColor))
              : Text(
            'Bank Name',
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
            ),
            textAlign: TextAlign.center,
          )),
          const SizedBox(height: 5),
          Container(
            height: 45,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: UIColors.primaryColor),
            ),
            child: DropdownButtonHideUnderline(
              child: Obx(() => DropdownButton<String>(
                value: parcelController.selectBank.value == 'Select'
                    ? null
                    : parcelController.selectBank.value,
                hint: const Text('Select Bank'),
                icon: const Icon(Icons.arrow_drop_down),
                isExpanded: true,
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    final selectedBank = parcelController.bankListData.firstWhere(
                          (element) => element.name == newValue,
                      orElse: () => parcelController.bankListData.first,
                    );
                    parcelController.selectBank.value = selectedBank.name ?? '';
                    parcelController.selectedBankId.value = selectedBank.id ?? 0;
                  }
                },
                items: parcelController.bankListData.map<DropdownMenuItem<String>>((bank) {
                  return DropdownMenuItem<String>(
                    value: bank.name,
                    child: Text(bank.name ?? ''),
                  );
                }).toList(),
              )),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: Get.width,
            child: Text(
              'branch',
              style: TextStyle(
                color: UIColors.blackColor,
                fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
              ),
              textAlign: TextAlign.left,
            ),
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: branchController,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 2.0),
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'A/C Name of Holder',
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: holderNameController,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 2.0),
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Bank A/C No',
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: bankAcNoController,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 2.0),
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Routing Number',
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: routingController,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 2.0),
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
            ),
          ),
          const SizedBox(height: 30),
          Container(
            width: Get.width,
            decoration: CustomDecoration().buttonDecoration(),
            child: TextButton(
              style: ButtonStyle(
                padding: WidgetStateProperty.all(const EdgeInsets.all(8.0)),
              ),
              onPressed: () {
                updateData();
              },
              child: Text(
                'Update',
                style: TextStyle(
                  fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget otherAccountWidget() {
    return Container(
      width: Get.width,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: Get.width,
            child: Text(
              'Other Accounts',
              style: TextStyle(
                fontSize: ResponsiveFlutter.of(context).fontSize(2.5),
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Bkash',
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: bkashController,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 2.0),
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: Get.width,
            child: Text(
              'Rocket',
              style: TextStyle(
                color: UIColors.blackColor,
                fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
              ),
              textAlign: TextAlign.left,
            ),
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: rocketController,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 2.0),
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Nagad',
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(1.8),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: nogodController,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 2.0),
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide(color: UIColors.primaryColor, width: 1.0),
              ),
            ),
          ),
          const SizedBox(height: 30),
          Container(
            width: Get.width,
            decoration: CustomDecoration().buttonDecoration(),
            child: TextButton(
              style: ButtonStyle(
                padding: WidgetStateProperty.all(const EdgeInsets.all(8.0)),
              ),
              onPressed: () {
                updateData();
              },
              child: Text(
                'Update',
                style: TextStyle(
                  fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void updateData() {
    FocusScope.of(context).unfocus();

    MerchantNetwork().updateUserData(
      phoneNumber: phoneController.text.isNotEmpty ? phoneController.text : null,
      pickLocation: pickupAddressController.text.isNotEmpty ? pickupAddressController.text : null,
      pickupPreference: (_selectedPickupPreference + 1).toString(),
      paymentMethod: (_selectedDefaultPayment + 1).toString(),
      withdrawal: (_selectedWithdrawal + 1).toString(),
      nameOfBank: parcelController.selectBank.value.isNotEmpty ? parcelController.selectBank.value : null,
      bankBranch: branchController.text.isNotEmpty ? branchController.text : null,
      bankAcHolder: holderNameController.text.isNotEmpty ? holderNameController.text : null,
      bankAcNo: bankAcNoController.text.isNotEmpty ? bankAcNoController.text : null,
      routingNumber: routingController.text.isNotEmpty ? routingController.text : null,
      bkashNumber: bkashController.text.isNotEmpty ? bkashController.text : null,
      rocketNumber: rocketController.text.isNotEmpty ? rocketController.text : null,
      nogodNumber: nogodController.text.isNotEmpty ? nogodController.text : null,
      pickupDistrict: _selectedNearestZone.toString(),
      context: Get.context!,
    ).then((value) {
      getData();
    });
  }

  Future<void> getAreaList() async {
    areaList.clear();

    try {
      final areaResponse = await GetAreaService()
          .fetchGetArea(districtId: parcelController.selectedDistrictId.value);

      if (areaResponse.areaList != null && areaResponse.areaList!.isNotEmpty) {
        setState(() {
          areaList.addAll(areaResponse.areaList!);
        });
      }
    } catch (e) {
      debugPrint('Error fetching area list: $e');
    }
  }
}
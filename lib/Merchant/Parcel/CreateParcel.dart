/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com;
Description: QuickTech IT maintain standard quality for Website and Creative Design
*/

import 'dart:convert';
import 'dart:developer';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:percelo_merchant/GlobalUtils/data_parser.dart';
import 'package:percelo_merchant/Merchant/Parcel/services/districts_service.dart';
import 'package:percelo_merchant/Merchant/Parcel/services/get_are_service.dart';
import 'package:percelo_merchant/Merchant/controller/quick_tech_news_contorller.dart';
import '../../GlobalUtils/Decoration.dart';
import '../../GlobalUtils/UI_Colors.dart';
import '../../Models/charge_model.dart';
import '../../Models/quick_tech_customer_info_model.dart';
import '../../Network/MerchantNetwork.dart';
import '../../Network/calculate_services.dart';
import '../../responsive_flutter.dart';
import '../Utils/MerchantBottomBar.dart';
import 'models/districts_model.dart';
import 'models/get_area_model.dart';

class QuickTechIT_CreateParcel extends StatefulWidget {
  const QuickTechIT_CreateParcel({super.key});

  @override
  QuickTechIT_CreateParcelState createState() =>
      QuickTechIT_CreateParcelState();
}

class QuickTechIT_CreateParcelState extends State<QuickTechIT_CreateParcel> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController customerNameController = TextEditingController();
  final TextEditingController senderNameController = TextEditingController();
  final TextEditingController customerPhoneController = TextEditingController();
  final TextEditingController senderPhoneController = TextEditingController();
  final TextEditingController deliveryAddressController = TextEditingController();
  final TextEditingController invoiceController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController lotNumber = TextEditingController();
  final TextEditingController cashCollectionController = TextEditingController(text: '0');
  final TextEditingController productPriceController = TextEditingController();
  final TextEditingController noteController = TextEditingController();
  final TextEditingController selfPriceController = TextEditingController();

  int? _selectDeliveryCharge;
  List<dynamic> _itemTitles = [];
  List<dynamic> _deliveryArea = [];
  int? _selectDeliveryItem;
  int? _selectDeliveyArea;

  int? _selectedDeliveryArea;
  String? deliveryAreaString;
  String? selectedDistrictName;

  List<dynamic> _serviceTitles = [];
  int deliveryCharge = 0;

  ChargeCalculateModel? calculatedCharge;
  bool isCalculatingCharge = false;

  final pref = GetStorage();
  RxBool isCourierUserType = RxBool(false);
  final newsController = Get.put(QuickTechNewsController());

  Key _districtDropdownKey = UniqueKey();
  Key _areaDropdownKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    debugPrint('User Type :::${pref.read('userTypeNew').toString()}');
    if (pref.read('userTypeNew') == 2) {
      isCourierUserType.value = true;
    } else {
      isCourierUserType.value = false;
    }
    debugPrint('Is Courier Type ::: ${isCourierUserType.value}');
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      final response = await http.get(
        Uri.parse('${MerchantNetwork.rootUrl}api/merchant/delivery-items'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (data.containsKey('services')) {
          if (!mounted) return;
          setState(() {
            _serviceTitles = data['services'] ?? [];
            if (_serviceTitles.isNotEmpty) {
              _selectDeliveryCharge = DataParser.toInt(_serviceTitles[0]['id']);
            }
            _itemTitles = data['items'] ?? [];
            if (_itemTitles.isNotEmpty) {
              _selectDeliveryItem = DataParser.toInt(_itemTitles[0]['id']);
              deliveryCharge = DataParser.toInt(_itemTitles[0]['charge']) ?? 0;
            }
            _deliveryArea = data['packages'] ?? [];
          });
          _updateDeliveryCharge();
        }
      } else {
        if (kDebugMode) {
          print('Failed to fetch data: ${response.statusCode}');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching delivery items: $e');
      }
    }
  }

  Future<void> _updateDeliveryCharge() async {
    if (_selectDeliveryCharge == null ||
        _selectDeliveyArea == null ||
        _selectDeliveryItem == null) {
      if (calculatedCharge != null && mounted) {
        setState(() {
          calculatedCharge = null;
        });
      }
      return;
    }

    final cod = cashCollectionController.text.trim();
    final weight = weightController.text.trim();

    try {
      if (mounted) {
        setState(() {
          isCalculatingCharge = true;
        });
      }
      final result = await costCalculateService(
        service: _selectDeliveryCharge.toString(),
        packId: _selectDeliveyArea.toString(),
        cod: cod.isEmpty ? '0' : cod,
        weightId: weight.isEmpty ? '0' : weight,
        item: _selectDeliveryItem.toString(),
      );
      if (mounted) {
        setState(() {
          calculatedCharge = result;
          isCalculatingCharge = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isCalculatingCharge = false;
        });
      }
      debugPrint('Error calculating delivery charge: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      primary: true,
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
          "Add new parcel",
          style: TextStyle(color: Colors.white),
        ),
      ),
      backgroundColor: UIColors.pageBackground,
      bottomNavigationBar: MerchantBottomBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              SizedBox(
                width: Get.width,
                child: Text(
                  "Delivery Service",
                  style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    fontWeight: FontWeight.bold,
                    color: UIColors.blackColor,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: Get.width,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                decoration: CustomDecoration().textFieldDecoration(),
                child: DropdownButtonFormField(
                  hint: Text(
                    "Select",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.withValues(alpha: 0.8),
                    ),
                  ),
                  decoration: const InputDecoration(
                    enabledBorder: InputBorder.none,
                  ),
                  validator: (value) =>
                      value == null ? "Select the delivery charge type" : null,
                  isExpanded: true,
                  initialValue: _selectDeliveryCharge,
                  onChanged: (newValue) {
                    setState(() {
                      _selectDeliveryCharge = DataParser.toInt(newValue);
                    });
                    _updateDeliveryCharge();
                  },
                  items: _serviceTitles.map<DropdownMenuItem<dynamic>>((item) {
                    return DropdownMenuItem(
                      value: DataParser.toInt(item['id']),
                      child: Text(item['title'].toString()),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: Get.width,
                child: Text(
                  "Customer's Name",
                  style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    fontWeight: FontWeight.bold,
                    color: UIColors.blackColor,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                decoration: CustomDecoration().textFieldDecoration(),
                child: TextFormField(
                  controller: customerNameController,
                  validator: (value) =>
                      (value == null || value.isEmpty) ? "Please enter Customer's name" : null,
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8)),
                    hintText: "কাস্টমারের নাম",
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: Get.width,
                child: Text(
                  "Customer's Phone Number",
                  style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    color: UIColors.blackColor,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                decoration: CustomDecoration().textFieldDecoration(),
                child: TextFormField(
                  controller: customerPhoneController,
                  validator: (phone) {
                    if (phone == null || phone.isEmpty) {
                      return "Enter The Phone Number";
                    } else if (phone.length != 11) {
                      return "Phone Number Must Be 11 Digits";
                    } else {
                      return null;
                    }
                  },
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8)),
                    hintText: "কাস্টমারের ফোন নাম্বার",
                  ),
                  onChanged: (v) {
                    if (v.trim().length == 11) {
                      newsController.getCustomerData(number: v);
                    } else {
                      newsController.customerInfoData.value =
                          QuickTechCustomerInfoModel();
                    }
                  },
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => newsController.customerInfoData.value.delivered == null
                    ? const SizedBox()
                    : Row(
                        children: [
                          Text(
                            'Delivered : ${newsController.customerInfoData.value.delivered} ',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Returned : ${newsController.customerInfoData.value.returned}',
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: Get.width,
                child: Text(
                  "Customer's Address",
                  style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    fontWeight: FontWeight.bold,
                    color: UIColors.blackColor,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                height: 100,
                decoration: CustomDecoration().textFieldDecoration(),
                child: TextFormField(
                  keyboardType: TextInputType.multiline,
                  maxLines: null,
                  controller: deliveryAddressController,
                  validator: (value) =>
                      (value == null || value.isEmpty) ? "Please Enter The Customer's Address" : null,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8)),
                    hintText: "কাস্টমারের ঠিকানা",
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Obx(
                () => isCourierUserType.value == true
                    ? Column(
                        children: [
                          SizedBox(
                            width: Get.width,
                            child: Text(
                              "Sender Name",
                              style: TextStyle(
                                fontSize: ResponsiveFlutter.of(context)
                                    .fontSize(2),
                                color: UIColors.blackColor,
                              ),
                              textAlign: TextAlign.left,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            decoration:
                                CustomDecoration().textFieldDecoration(),
                            child: TextFormField(
                              controller: senderNameController,
                              validator: (value) =>
                                  (value == null || value.isEmpty) ? "Please enter Sender name" : null,
                              keyboardType: TextInputType.text,
                              decoration: InputDecoration(
                                contentPadding:
                                    const EdgeInsets.fromLTRB(20, 0, 20, 0),
                                border: InputBorder.none,
                                hintStyle: TextStyle(
                                  color: Colors.grey.withValues(alpha: 0.8),
                                ),
                                hintText: "Sender Name",
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: Get.width,
                            child: Text(
                              "Sender Phone Number",
                              style: TextStyle(
                                fontSize: ResponsiveFlutter.of(context)
                                    .fontSize(2),
                                color: UIColors.blackColor,
                              ),
                              textAlign: TextAlign.left,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            decoration:
                                CustomDecoration().textFieldDecoration(),
                            child: TextFormField(
                              controller: senderPhoneController,
                              validator: (phone) {
                                if (phone == null || phone.isEmpty) {
                                  return "Enter The Phone Number";
                                } else if (phone.length != 11) {
                                  return "Phone Number Must Be 11 Digits";
                                } else {
                                  return null;
                                }
                              },
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: InputDecoration(
                                contentPadding:
                                    const EdgeInsets.fromLTRB(20, 0, 20, 0),
                                border: InputBorder.none,
                                hintStyle: TextStyle(
                                  color: Colors.grey.withValues(alpha: 0.8),
                                ),
                                hintText: "Sender Phone Number",
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      )
                    : const SizedBox(),
              ),
              SizedBox(
                width: Get.width,
                child: Text(
                  "Weight (in KG)",
                  style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    fontWeight: FontWeight.bold,
                    color: UIColors.blackColor,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                decoration: CustomDecoration().textFieldDecoration(),
                child: TextFormField(
                  controller: weightController,
                  onChanged: (val) {
                    _updateDeliveryCharge();
                  },
                  validator: (value) =>
                      (value == null || value.isEmpty) ? "Please Enter The Parcel Weight" : null,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8)),
                    hintText: "ওজন লিখুন",
                  ),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: Get.width,
                child: Text(
                  "Cash Collection Amount",
                  style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    fontWeight: FontWeight.bold,
                    color: UIColors.blackColor,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                decoration: CustomDecoration().textFieldDecoration(),
                child: TextFormField(
                  controller: cashCollectionController,
                  onChanged: (val) {
                    _updateDeliveryCharge();
                  },
                  validator: (value) =>
                      (value == null || value.isEmpty) ? "Please Enter The Amount" : null,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8)),
                    hintText: "টাকা জমার পরিমাণ",
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: Get.width,
                child: Text(
                  "Delivery Area ",
                  style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    fontWeight: FontWeight.bold,
                    color: UIColors.blackColor,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: Get.width,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                decoration: CustomDecoration().textFieldDecoration(),
                child: DropdownButtonFormField(
                  hint: Text(
                    "Select delivery area",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.withValues(alpha: 0.8),
                    ),
                  ),
                  decoration: const InputDecoration(
                    enabledBorder: InputBorder.none,
                  ),
                  validator: (value) => value == null
                      ? "Please select the type of delivery area"
                      : null,
                  isExpanded: true,
                  initialValue: _selectDeliveyArea,
                  onChanged: (newValue) async {
                    setState(() {
                      _selectDeliveyArea = DataParser.toInt(newValue);
                      selectedDistrictName = null;
                      _selectedDistrict = null;
                      deliveryAreaString = null;
                      _selectedDeliveryArea = null;
                      areaList.clear();
                      _districtDropdownKey = UniqueKey();
                      _areaDropdownKey = UniqueKey();
                    });
                    _updateDeliveryCharge();
                    await setDistrictsList();
                  },
                  items: _deliveryArea.map<DropdownMenuItem<dynamic>>((item) {
                    return DropdownMenuItem(
                      value: DataParser.toInt(item['id']),
                      child: Text(item['title'].toString()),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10),
              selectDistrictWidget(context),
              selectAreaWidget(context),
              SizedBox(
                width: Get.width,
                child: Text(
                  "Lot Number (Optional)",
                  style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    color: UIColors.blackColor,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                decoration: CustomDecoration().textFieldDecoration(),
                child: TextFormField(
                  controller: lotNumber,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8)),
                    hintText: "লট নাম্বার লিখুন",
                  ),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: Get.width,
                child: Text(
                  "Delivery Item",
                  style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    fontWeight: FontWeight.bold,
                    color: UIColors.blackColor,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: Get.width,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                decoration: CustomDecoration().textFieldDecoration(),
                child: DropdownButtonFormField<int>(
                  hint: Text(
                    "Select",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.withValues(alpha: 0.8),
                    ),
                  ),
                  decoration: const InputDecoration(
                    enabledBorder: InputBorder.none,
                  ),
                  validator: (value) =>
                      value == null ? "Select The Delivery Item Type" : null,
                  isExpanded: true,
                  initialValue: _selectDeliveryItem,
                  onChanged: (int? newValue) {
                    if (newValue == null) return;
                    setState(() {
                      _selectDeliveryItem = DataParser.toInt(newValue);
                    });
                    _updateDeliveryCharge();
                  },
                  items: _itemTitles.map<DropdownMenuItem<int>>((item) {
                    final itemId = DataParser.toInt(item['id']);
                    return DropdownMenuItem<int>(
                      value: itemId,
                      onTap: () {
                        setState(() {
                          deliveryCharge = DataParser.toInt(item['charge']) ?? 0;
                        });
                      },
                      child: Text(item['title'].toString()),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: Get.width,
                child: Text(
                  "Invoice ID (Optional)",
                  style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    fontWeight: FontWeight.bold,
                    color: UIColors.blackColor,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                decoration: CustomDecoration().textFieldDecoration(),
                child: TextFormField(
                  controller: selfPriceController,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8)),
                    hintText: "ইনভয়েস আইডি",
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: Get.width,
                child: Text(
                  "Note (Optional)",
                  style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2),
                    color: UIColors.blackColor,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                height: 100,
                decoration: CustomDecoration().textFieldDecoration(),
                child: TextFormField(
                  keyboardType: TextInputType.multiline,
                  maxLines: null,
                  controller: noteController,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8)),
                    hintText: "নোট",
                  ),
                ),
              ),
              const SizedBox(height: 20),
              deliveryChargeDetails(),
              const SizedBox(height: 20),
              Container(
                width: Get.width,
                decoration: CustomDecoration()
                    .buttonDecoration()
                    .copyWith(color: Colors.green),
                child: TextButton(
                  style: ButtonStyle(
                    padding: WidgetStateProperty.all(
                      const EdgeInsets.all(8.0),
                    ),
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      String phoneNumber = customerPhoneController.text;
                      String address = deliveryAddressController.text;
                      String note = noteController.text;

                      await MerchantNetwork().createRedBugParcel(
                        cod: cashCollectionController.text,
                        selfPrice: selfPriceController.text,
                        recipientName: customerNameController.text,
                        address: address,
                        phone: phoneNumber,
                        lot: lotNumber.text.isNotEmpty ? lotNumber.text : '1',
                        parcelWeight: weightController.text,
                        note: note,
                        item: _selectDeliveryItem.toString(),
                        service: _selectDeliveryCharge.toString(),
                        districtId: _selectedDistrict?.toString(),
                        areaId: _selectedDeliveryArea?.toString(),
                        package: _selectDeliveyArea.toString(),
                      );

                      if (!mounted) return;
                      setState(() {
                        cashCollectionController.text = '0';
                        selfPriceController.clear();
                        senderNameController.clear();
                        senderPhoneController.clear();
                        customerNameController.clear();
                        deliveryAddressController.clear();
                        customerPhoneController.clear();
                        lotNumber.clear();
                        weightController.clear();
                        noteController.clear();
                        _selectDeliveryItem = null;
                        _selectDeliveryCharge = null;
                        _selectedDistrict = null;
                        _selectedDeliveryArea = null;
                        _selectDeliveyArea = null;
                        selectedDistrictName = null;
                        deliveryAreaString = null;
                        _districtDropdownKey = UniqueKey();
                        _areaDropdownKey = UniqueKey();
                        calculatedCharge = null;
                        newsController.customerInfoData.value =
                            QuickTechCustomerInfoModel();
                      });
                    }
                  },
                  child: Text(
                    "Submit",
                    style: TextStyle(
                      fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 70),
            ],
          ),
        ),
      ),
    );
  }

  List<DistrictList> districtsList = [];
  int? _selectedDistrict;

  Future<List<DistrictList>> setDistrictsList() async {
    if (_selectDeliveyArea == null) return [];
    _selectedDistrict = null;
    districtsList.clear();
    try {
      DistrictsModel temp = await DistrictsService().fetchDistricts(
        divisionId: _selectDeliveyArea!,
        isFromRegister: false,
      );

      if (temp.districtList != null) {
        districtsList = temp.districtList!;
        if (mounted) {
          setState(() {});
        }
        return districtsList;
      }
    } catch (e) {
      debugPrint('Error fetching districts: $e');
    }
    return [];
  }

  Widget selectDistrictWidget(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: Get.width,
            child: Text(
              "Select District (Optional)",
              style: TextStyle(
                fontSize: ResponsiveFlutter.of(context).fontSize(2),
                fontWeight: FontWeight.bold,
                color: UIColors.blackColor,
              ),
              textAlign: TextAlign.left,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: Get.width,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: CustomDecoration().textFieldDecoration(),
            child: DropdownSearch<String>(
              key: _districtDropdownKey,
              items: (filter, infiniteScrollProps) async {
                if (_selectDeliveyArea == null) return [];
                if (districtsList.isEmpty) {
                  await setDistrictsList();
                }
                final list = districtsList
                    .where((e) => e.name != null)
                    .map((e) => e.name!)
                    .toList();
                if (filter.isNotEmpty) {
                  return list
                      .where((name) =>
                          name.toLowerCase().contains(filter.toLowerCase()))
                      .toList();
                }
                return list;
              },
              selectedItem: selectedDistrictName,
              onChanged: (value) async {
                setState(() {
                  selectedDistrictName = value;
                  if (value != null) {
                    for (var i = 0; i < districtsList.length; i++) {
                      if (districtsList[i].name == value) {
                        _selectedDistrict = DataParser.toInt(districtsList[i].id);
                        break;
                      }
                    }
                    log(_selectedDistrict.toString());
                    deliveryAreaString = null;
                    _selectedDeliveryArea = null;
                    areaList = [];
                    _areaDropdownKey = UniqueKey();
                  }
                });
                if (value != null) {
                  await getAreaList();
                }
              },
              popupProps: PopupProps.menu(
                showSearchBox: true,
                itemBuilder: (context, item, isDisabled, isSelected) => Container(
                  margin: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Text(item),
                ),
              ),
              decoratorProps: DropDownDecoratorProps(
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  hintText: 'Select District',
                  hintStyle: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.withValues(alpha: 0.8),
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<AreaList> areaList = [];

  Future<List<AreaList>> getAreaList() async {
    if (_selectedDistrict == null) return [];
    areaList.clear();
    try {
      final value = await GetAreaService()
          .fetchGetArea(districtId: _selectedDistrict!);
      if (value.areaList != null && value.areaList!.isNotEmpty) {
        areaList = List.from(value.areaList!);
        if (mounted) {
          setState(() {});
        }
        return areaList;
      }
    } catch (e) {
      debugPrint('Error fetching area list: $e');
    }
    return [];
  }

  Widget selectAreaWidget(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: Get.width,
            child: Text(
              "Select Police Station (Optional)",
              style: TextStyle(
                fontSize: ResponsiveFlutter.of(context).fontSize(2),
                fontWeight: FontWeight.bold,
                color: UIColors.blackColor,
              ),
              textAlign: TextAlign.left,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: Get.width,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: CustomDecoration().textFieldDecoration(),
            child: DropdownSearch<String>(
              key: _areaDropdownKey,
              items: (filter, infiniteScrollProps) async {
                if (_selectedDistrict == null) return [];
                if (areaList.isEmpty) {
                  await getAreaList();
                }
                final list = areaList
                    .where((e) => e.name != null)
                    .map((e) => e.name!)
                    .toList();
                if (filter.isNotEmpty) {
                  return list
                      .where((name) =>
                          name.toLowerCase().contains(filter.toLowerCase()))
                      .toList();
                }
                return list;
              },
              selectedItem: deliveryAreaString,
              onChanged: (value) {
                setState(() {
                  deliveryAreaString = value;
                  if (value != null) {
                    for (var i = 0; i < areaList.length; i++) {
                      if (areaList[i].name == value) {
                        log(areaList[i].toJson().toString());
                        _selectedDeliveryArea = DataParser.toInt(areaList[i].id);
                        break;
                      }
                    }
                    log(_selectedDeliveryArea.toString());
                  }
                });
              },
              popupProps: PopupProps.menu(
                showSearchBox: true,
                itemBuilder: (context, item, isDisabled, isSelected) => Container(
                  margin: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Text(item),
                ),
              ),
              decoratorProps: DropDownDecoratorProps(
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  hintText: 'Select Police Station',
                  hintStyle: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.withValues(alpha: 0.8),
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget deliveryChargeDetails() {
    final double cashCollectionValue =
        double.tryParse(cashCollectionController.text) ?? 0.0;

    final double calculatedDeliveryCharge =
        DataParser.toDouble(calculatedCharge?.deliveryCharge) ?? 0.0;
    final double calculatedCodCharge =
        DataParser.toDouble(calculatedCharge?.codCharge) ?? 0.0;
    final double itemChargeValue = DataParser.toDouble(deliveryCharge) ?? 0.0;

    final double totalPayable =
        cashCollectionValue - (calculatedDeliveryCharge + calculatedCodCharge);

    String formatAmount(double amount) {
      if (amount == amount.roundToDouble()) {
        return amount.toInt().toString();
      }
      return amount.toStringAsFixed(2);
    }

    return Container(
      width: Get.width,
      color: Colors.grey[300],
      child: Column(
        children: [
          Container(
            width: Get.width,
            padding: const EdgeInsets.fromLTRB(10, 15, 10, 5),
            child: Text(
              "Details Of Delivery Charges",
              style: TextStyle(
                fontSize: ResponsiveFlutter.of(context).fontSize(2.8),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Divider(
            thickness: 3,
            color: UIColors.primaryColor,
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 5),
            child: Column(
              children: [
                /// Cash Collection
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Cash Collection",
                      style: TextStyle(color: Colors.black, fontSize: 19),
                    ),
                    Text(
                      "${formatAmount(cashCollectionValue)} Tk",
                      style: TextStyle(
                        fontSize:
                            ResponsiveFlutter.of(context).fontSize(2.2),
                      ),
                    ),
                  ],
                ),

                /// Delivery Charges
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Delivery Charges',
                      style: TextStyle(color: Colors.black, fontSize: 19),
                    ),
                    Text(
                      isCalculatingCharge
                          ? 'Calculating...'
                          : '৳ ${formatAmount(calculatedDeliveryCharge)} TK',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                /// Item Charges
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Item Charges",
                      style: TextStyle(color: Colors.black, fontSize: 19),
                    ),
                    Text(
                      "${formatAmount(itemChargeValue)} Tk",
                      style: TextStyle(
                        fontSize:
                            ResponsiveFlutter.of(context).fontSize(2.2),
                      ),
                    ),
                  ],
                ),

                /// COD Charges
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'COD Charges',
                      style: TextStyle(color: Colors.black, fontSize: 19),
                    ),
                    Text(
                      isCalculatingCharge
                          ? 'Calculating...'
                          : '৳ ${formatAmount(calculatedCodCharge)} TK',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Divider(
            thickness: 2,
            color: UIColors.blackColor,
          ),

          /// Total Amount Payable
          Container(
            padding: const EdgeInsets.fromLTRB(20, 5, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount Payable',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  isCalculatingCharge
                      ? 'Calculating...'
                      : '৳ ${formatAmount(totalPayable)} TK',
                  style: TextStyle(
                    fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: Get.width,
            padding: const EdgeInsets.fromLTRB(20, 5, 20, 20),
            child: Text(
              "Note: If you receive a request after 5 PM, it will be processed the next day",
              style: TextStyle(
                fontSize: ResponsiveFlutter.of(context).fontSize(2),
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    customerNameController.dispose();
    senderNameController.dispose();
    customerPhoneController.dispose();
    senderPhoneController.dispose();
    deliveryAddressController.dispose();
    invoiceController.dispose();
    weightController.dispose();
    lotNumber.dispose();
    cashCollectionController.dispose();
    productPriceController.dispose();
    noteController.dispose();
    selfPriceController.dispose();
    super.dispose();
  }
}

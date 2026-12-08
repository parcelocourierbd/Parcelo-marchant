
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../GlobalUtils/Decoration.dart';
import '../../GlobalUtils/UI_Colors.dart';
import '../../Network/MerchantNetwork.dart';
import '../../responsive_flutter.dart';
import '../Parcel/models/districts_model.dart';
import '../Parcel/models/division_model.dart';
import '../Parcel/models/get_area_model.dart';
import '../Parcel/services/districts_service.dart';
import '../Parcel/services/get_are_service.dart';
import '../controller/quick_tech_registration_controller.dart';

class QuickTechIT_MerchantRegistration extends StatefulWidget {
  const QuickTechIT_MerchantRegistration({super.key});

  @override
  State<QuickTechIT_MerchantRegistration> createState() =>
      _QuickTechIT_MerchantRegistrationState();
}

class _QuickTechIT_MerchantRegistrationState
    extends State<QuickTechIT_MerchantRegistration> {
  final nameOfBusinessController = TextEditingController();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final addressController = TextEditingController();
  final businessUrlController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final authController = Get.put(QuickTechRegistrationController());
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  List<DistrictList> districtsList = [];
  List<DivisionList> divisionList = [];
  List<AreaList> areaList = [];

  int? _selectedDivision;
  int? _selectedDistrict;
  int? _selectedDeliveryArea;

  @override
  void initState() {
    super.initState();
    getDivision();
  }

  Future<void> getDivision() async {
    final temp = await DistrictsService().fetchDivision();
    setState(() {
      divisionList = temp.divisionList ?? [];
    });
  }

  Future<void> setDistrictsList() async {
    _selectedDistrict = null;
    districtsList.clear();
    if (_selectedDivision != null) {
      final temp =
      await DistrictsService().fetchDistricts(divisionId: _selectedDivision!,isFromRegister: true);
      setState(() {
        districtsList = temp.districtList ?? [];
      });
    }
  }

  Future<void> getAreaList() async {
    areaList.clear();
    if (_selectedDistrict != null) {
      final value =
      await GetAreaService().fetchGetArea(districtId: _selectedDistrict!);
      if (value.areaList?.isNotEmpty ?? false) {
        setState(() {
          areaList.addAll(value.areaList!);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UIColors.pageBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: Get.width,
                child: Text(
                  "Register",
                  style: TextStyle(
                    color: UIColors.blackColor,
                    fontSize: ResponsiveFlutter.of(context).fontSize(3.5),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 30),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildTextField(
                        label: "Business Name",
                        controller: nameOfBusinessController,
                        hint: "Business Name",
                        icon: Icons.business_center,
                        validatorMsg: "Enter your Business Name"),
                    const SizedBox(height: 10),
                    _buildTextField(
                        label: "Your Name",
                        controller: nameController,
                        hint: "Your Name",
                        icon: Icons.person,
                        validatorMsg: "Enter your Name"),
                    const SizedBox(height: 10),
                    _buildTextField(
                        label: "Mobile Number",
                        controller: phoneController,
                        hint: "Mobile Number",
                        icon: Icons.phone_iphone,
                        validatorMsg: "Enter your Phone Number",
                        inputType: TextInputType.phone,
                        inputFormatter: FilteringTextInputFormatter.digitsOnly,
                        length: 11),
                    const SizedBox(height: 10),
                    _buildTextField(
                        label: "Email",
                        controller: emailController,
                        hint: "Email",
                        icon: Icons.email,
                        validatorMsg: "Enter valid Email",
                        inputType: TextInputType.emailAddress,
                        emailValidator: true),
                    const SizedBox(height: 10),

                    /// Division Dropdown
                    _buildDropdown(
                      label: "Select Division",
                      items: divisionList.map((e) => e.name ?? '').toList(),
                      onChanged: (value) {
                        _selectedDivision =
                            divisionList.firstWhere((e) => e.name == value).id;
                        setDistrictsList();
                      },
                    ),
                    const SizedBox(height: 10),

                    /// District Dropdown
                    _buildDropdown(
                      label: "Select District",
                      items: districtsList.map((e) => e.name ?? '').toList(),
                      onChanged: (value) {
                        _selectedDistrict =
                            districtsList.firstWhere((e) => e.name == value).id;
                        getAreaList();
                      },
                    ),
                    const SizedBox(height: 10),

                    /// Area Dropdown
                    _buildDropdown(
                      label: "Select Area",
                      items: areaList.map((e) => e.name ?? '').toList(),
                      onChanged: (value) {
                        _selectedDeliveryArea =
                            areaList.firstWhere((e) => e.name == value).id;
                      },
                    ),
                    const SizedBox(height: 10),

                    /// Password
                    _buildTextField(
                        label: "Password",
                        controller: passwordController,
                        hint: "Password",
                        icon: Icons.vpn_key,
                        validatorMsg: "Password must be at least 8 characters",
                        obscureText: true),

                    const SizedBox(height: 10),

                    /// Account Type
                    Obx(
                          () => PopupMenuButton<String>(
                        elevation: 10.2,
                        offset: const Offset(50, 30),
                        padding: const EdgeInsets.all(0.0),
                        shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(10))),
                        onSelected: (_) {},
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            onTap: () {
                              authController.selectedAccountId.value = 1;
                              authController.selectedAccountTypeName.value =
                              'E/F Com';
                            },
                            value: 'E/F Com',
                            child: const Text('E/F Com'),
                          ),
                          PopupMenuItem(
                            onTap: () {
                              authController.selectedAccountId.value = 2;
                              authController.selectedAccountTypeName.value =
                              'Courier';
                            },
                            value: 'Courier',
                            child: const Text('Courier'),
                          ),
                          PopupMenuItem(
                            onTap: () {
                              authController.selectedAccountId.value = 3;
                              authController.selectedAccountTypeName.value =
                              'Others';
                            },
                            value: 'Others',
                            child: const Text('Others'),
                          ),
                        ],
                        child: Container(
                          decoration: CustomDecoration().textFieldDecoration(),
                          child: TextFormField(
                            enabled: false,
                            decoration: InputDecoration(
                              enabled: false,
                              contentPadding:
                              const EdgeInsets.fromLTRB(20, 15, 20, 15),
                              border: InputBorder.none,
                              hintStyle: TextStyle(
                                  color: Colors.grey.withValues(alpha: 0.8)),
                              hintText: authController
                                  .selectedAccountTypeName.value.isNotEmpty
                                  ? authController.selectedAccountTypeName.value
                                  : "Account Type",
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    /// Register Button
                    Container(
                      width: Get.width,
                      decoration: CustomDecoration().buttonDecoration(),
                      child: TextButton(
                        style: ButtonStyle(
                            padding: WidgetStateProperty.all(
                                const EdgeInsets.all(8.0))),
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            FocusScope.of(context).unfocus();
                            MerchantNetwork().anotherregister(
                              businessName: nameOfBusinessController.text,
                              name: nameController.text,
                              divisionId: _selectedDivision?.toString() ?? '',
                              districtId: _selectedDistrict?.toString() ?? '',
                              areaId: _selectedDeliveryArea?.toString() ?? '',
                              phoneNumber: phoneController.text,
                              email: emailController.text,
                              password: passwordController.text,
                              userType:
                              authController.selectedAccountId.value.toString(),
                            );
                          }
                        },
                        child: Text(
                          "Register".tr,
                          style: TextStyle(
                              fontSize:
                              ResponsiveFlutter.of(context).fontSize(2.2),
                              color: Colors.white),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      "Already Have An Account?",
                      style: TextStyle(
                        fontSize: ResponsiveFlutter.of(context).fontSize(2),
                        color: UIColors.blackColor,
                      ),
                    ),
                    InkWell(
                      onTap: () => Get.toNamed('/merchant/login'),
                      child: Text(
                        "Login",
                        style: TextStyle(
                            fontSize:
                            ResponsiveFlutter.of(context).fontSize(2),
                            color: UIColors.primaryColor,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required String validatorMsg,
    TextInputType inputType = TextInputType.text,
    TextInputFormatter? inputFormatter,
    int? length,
    bool obscureText = false,
    bool emailValidator = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: UIColors.blackColor,
            fontSize: ResponsiveFlutter.of(context).fontSize(2),
          ),
        ),
        const SizedBox(height: 5),
        Container(
          decoration: CustomDecoration().textFieldDecoration(),
          child: TextFormField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: inputType,
            inputFormatters: inputFormatter != null ? [inputFormatter] : [],
            validator: (value) {
              if (value == null || value.isEmpty) return validatorMsg;
              if (length != null && value.length != length) {
                return "Must be $length digits";
              }
              if (emailValidator &&
                  !RegExp(
                      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                      .hasMatch(value)) {
                return "Enter valid Email";
              }
              return null;
            },
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
              prefixIcon: Icon(icon, color: UIColors.primaryColor),
              border: InputBorder.none,
              hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8)),
              hintText: hint,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    String? selectedItem,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: ResponsiveFlutter.of(context).fontSize(2),
            color: UIColors.blackColor,
          ),
        ),
        const SizedBox(height: 5),
        DropdownSearch<String>(
          items: (filter, _) async {
            return items;
          },
          selectedItem: selectedItem,
          onChanged: onChanged,
          popupProps: PopupProps.menu(
            showSearchBox: true,
            itemBuilder: (context, item, isDisabled, isSelected) => Container(
              padding: const EdgeInsets.all(15),
              child: Text(item),
            ),
          ),
          decoratorProps: DropDownDecoratorProps(
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
              hintText: 'Select $label',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
          ),
        ),
      ],
    );
  }
}


import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import '../../design/app_theme.dart';
import '../../design/auth_shell.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../Network/MerchantNetwork.dart';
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
    return AuthShell(
      title: 'Create your account',
      subtitle: 'Start sending parcels with Parcelo Courier',
      showBack: true,
      children: [
        Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _buildTextField(
                label: 'Business name',
                controller: nameOfBusinessController,
                icon: Icons.business_center_outlined,
                validatorMsg: 'Enter your business name'),
            _buildTextField(
                label: 'Your name',
                controller: nameController,
                icon: Icons.person_outline,
                validatorMsg: 'Enter your name'),
            _buildTextField(
                label: 'Mobile number',
                controller: phoneController,
                icon: Icons.phone_iphone,
                validatorMsg: 'Enter your phone number',
                inputType: TextInputType.phone,
                inputFormatter: FilteringTextInputFormatter.digitsOnly,
                length: 11),
            _buildTextField(
                label: 'Email',
                controller: emailController,
                icon: Icons.email_outlined,
                validatorMsg: 'Enter valid email',
                inputType: TextInputType.emailAddress,
                emailValidator: true),
            _buildDropdown(
              label: 'Division',
              items: divisionList.map((e) => e.name ?? '').toList(),
              onChanged: (value) {
                _selectedDivision = divisionList.firstWhere((e) => e.name == value).id;
                setDistrictsList();
              },
            ),
            _buildDropdown(
              label: 'District',
              items: districtsList.map((e) => e.name ?? '').toList(),
              onChanged: (value) {
                _selectedDistrict = districtsList.firstWhere((e) => e.name == value).id;
                getAreaList();
              },
            ),
            _buildDropdown(
              label: 'Area',
              items: areaList.map((e) => e.name ?? '').toList(),
              onChanged: (value) {
                _selectedDeliveryArea = areaList.firstWhere((e) => e.name == value).id;
              },
            ),
            _buildTextField(
                label: 'Password',
                controller: passwordController,
                icon: Icons.lock_outline,
                validatorMsg: 'Password must be at least 8 characters',
                obscureText: true),
            Obx(() => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: DropdownButtonFormField<int>(
                    initialValue: authController.selectedAccountId.value == 0
                        ? null
                        : authController.selectedAccountId.value,
                    decoration: const InputDecoration(
                      labelText: 'Account type',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('E/F Com')),
                      DropdownMenuItem(value: 2, child: Text('Courier')),
                      DropdownMenuItem(value: 3, child: Text('Others')),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      authController.selectedAccountId.value = v;
                      authController.selectedAccountTypeName.value =
                          const {1: 'E/F Com', 2: 'Courier', 3: 'Others'}[v]!;
                    },
                  ),
                )),
            const SizedBox(height: 6),
            AuthButton('Register', onPressed: () {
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
                  userType: authController.selectedAccountId.value.toString(),
                );
              }
            }),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Text('Already have an account?', style: TextStyle(color: AppTokens.textMuted)),
              TextButton(
                onPressed: () => Get.toNamed('/merchant/login'),
                child: const Text('Login', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ]),
          ]),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String validatorMsg,
    TextInputType inputType = TextInputType.text,
    TextInputFormatter? inputFormatter,
    int? length,
    bool obscureText = false,
    bool emailValidator = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: inputType,
        inputFormatters: inputFormatter != null ? [inputFormatter] : [],
        validator: (value) {
          if (value == null || value.isEmpty) return validatorMsg;
          if (length != null && value.length != length) return 'Must be $length digits';
          if (obscureText && value.length < 8) return validatorMsg;
          if (emailValidator &&
              !RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                  .hasMatch(value)) {
            return 'Enter valid email';
          }
          return null;
        },
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    String? selectedItem,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownSearch<String>(
        items: (filter, _) async => items,
        selectedItem: selectedItem,
        onChanged: onChanged,
        popupProps: PopupProps.menu(
          showSearchBox: true,
          itemBuilder: (context, item, isDisabled, isSelected) =>
              Padding(padding: const EdgeInsets.all(14), child: Text(item)),
        ),
        decoratorProps: DropDownDecoratorProps(
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: const Icon(Icons.place_outlined),
          ),
        ),
      ),
    );
  }
}

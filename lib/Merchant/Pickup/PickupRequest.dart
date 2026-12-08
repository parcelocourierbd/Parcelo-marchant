/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com;
Description: QuickTech IT maintain standard quality for Website and Creative Design
*/

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../GlobalUtils/Decoration.dart';
import '../../Models/NearestZoneModel.dart';
import '../../Network/MerchantNetwork.dart';
import '../../GlobalUtils/UI_Colors.dart';
import '../../Merchant/Utils/MerchantBottomBar.dart';
import '../../responsive_flutter.dart';


class QuickTechIT_PickupRequest extends StatefulWidget {
  const QuickTechIT_PickupRequest({super.key});

  @override
  QuickTechIT_PickupRequestState createState() =>
      QuickTechIT_PickupRequestState();
}

class QuickTechIT_PickupRequestState
    extends State<QuickTechIT_PickupRequest> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  String? type = Get.parameters['type'];

  final TextEditingController pickupAddressController = TextEditingController();
  final TextEditingController noteController = TextEditingController();
  final TextEditingController estimatedParcelController =
  TextEditingController();

  bool regularPickup = true;

  List<NearestZoneModel> area = [];
  int? _selectedArea;

  @override
  void initState() {
    super.initState();
    _loadNearestZones();
  }

  Future<void> _loadNearestZones() async {
    try {
      final zones = await MerchantNetwork().getNearestZones();
      setState(() {
        area = zones;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to load areas: $e',
          snackPosition: SnackPosition.TOP);
    }
  }

  void _submitRequest() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedArea == null) {
      Get.snackbar('Validation', 'Please select an area',
          snackPosition: SnackPosition.TOP);
      return;
    }

    final requestType = int.tryParse(type ?? '') ?? 0;

    MerchantNetwork().createPickupRequest(
      requestType,
      _selectedArea!,
      pickupAddressController.text,
      noteController.text,
      estimatedParcelController.text,
    );

    Get.snackbar('Success', 'Pickup request sent successfully',
        snackPosition: SnackPosition.TOP);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        elevation: 0,
        backgroundColor: UIColors.primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        automaticallyImplyLeading: true,
        title: const Text(
          "Pickup Request",
          style: TextStyle(color: Colors.white),
        ),
      ),
      backgroundColor: UIColors.pageBackground,
      bottomNavigationBar:  MerchantBottomBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildLabel("Pick up address"),
              _buildTextField(
                controller: pickupAddressController,
                hint: "Pick up address",
                validator: (value) =>
                value == null || value.isEmpty ? 'Enter pick up address' : null,
              ),
              const SizedBox(height: 10),
              _buildLabel("Area"),
              _buildAreaDropdown(),
              const SizedBox(height: 10),
              _buildLabel("Notes (optional)"),
              _buildTextField(
                controller: noteController,
                hint: "Note",
              ),
              const SizedBox(height: 10),
              _buildLabel("Estimated Parcel (Optional)"),
              _buildTextField(
                controller: estimatedParcelController,
                hint: "Estimated parcels",
              ),
              const SizedBox(height: 10),
              CheckboxListTile(
                title: Text(
                  'Regular pickup',
                  style: TextStyle(
                      fontSize: ResponsiveFlutter.of(context).fontSize(2)),
                ),
                value: regularPickup,
                onChanged: (bool? value) {
                  setState(() {
                    regularPickup = value ?? true;
                  });
                },
                activeColor: Colors.green,
                checkColor: Colors.white,
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  style: ButtonStyle(backgroundColor: WidgetStateProperty.all(UIColors.primaryColor),

                  ),
                  onPressed: _submitRequest,
                  child: Text(
                    'Send Request',
                    style: TextStyle(
                        fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
                        color: Colors.white),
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

  Widget _buildLabel(String text) {
    return Container(
      width: Get.width,
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: TextStyle(
          fontSize: ResponsiveFlutter.of(context).fontSize(2),
          color: UIColors.blackColor,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    String? hint,
    String? Function(String?)? validator,
  }) {
    return Container(
      height: 100,
      decoration: CustomDecoration().textFieldDecoration(),
      child: TextFormField(
        controller: controller,
        maxLines: null,
        keyboardType: TextInputType.multiline,
        validator: validator,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          border: InputBorder.none,
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8)),
        ),
      ),
    );
  }

  Widget _buildAreaDropdown() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: CustomDecoration().textFieldDecoration(),
      child: DropdownButtonFormField<int>(
        value: _selectedArea,
        hint: Text(
          "Select Area",
          style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(2),
              color: Colors.grey.withValues(alpha: 0.8)),
        ),
        decoration: const InputDecoration(
          enabledBorder: InputBorder.none,
        ),
        validator: (value) => value == null ? 'Please select an area' : null,
        isExpanded: true,
        items: area
            .map<DropdownMenuItem<int>>((NearestZoneModel zone) {
          return DropdownMenuItem<int>(
            value: zone.id,
            child: Text(zone.zonename),
          );
        })
            .toList(),
        onChanged: (value) => setState(() => _selectedArea = value),
      ),
    );
  }
}
/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com;
Description: QuickTech IT maintain standard quality for Website and Creative Design
*/

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../GlobalUtils/Decoration.dart';
import '../../GlobalUtils/UI_Colors.dart';
import '../../Models/ParcelDetailModel.dart';
import '../../Network/MerchantNetwork.dart';
import '../../responsive_flutter.dart';
import '../Utils/MerchantBottomBar.dart';

class QuickTechIT_EditParcel extends StatefulWidget {
  const QuickTechIT_EditParcel({super.key});

  @override
  QuickTechIT_EditParcelState createState() => QuickTechIT_EditParcelState();
}

class QuickTechIT_EditParcelState extends State<QuickTechIT_EditParcel> {
  late final String parcelId;
  ParcelDetailModel? parcel;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  bool _isLoading = false;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    parcelId = Get.parameters['id'] ?? '';
    _loadParcelDetails();
  }

  Future<void> _loadParcelDetails() async {
    if (parcelId.isEmpty) {
      _showError('Invalid parcel ID');
      Get.back();
      return;
    }

    setState(() => _isLoading = true);

    try {
      final parcelData = await MerchantNetwork().getParcelDetails(parcelId);

      setState(() {
        parcel = parcelData;
        _phoneController.text = parcelData.recipientPhone ?? '';
        _noteController.text = parcelData.note ?? '';
      });
        } catch (e) {
      _showError('Failed to load parcel details');
      if (kDebugMode) print('Error loading parcel: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateParcel() async {
    if (!_formKey.currentState!.validate()) {
      _showError('Please fill all required fields correctly');
      return;
    }

    if (parcel == null) {
      _showError('Parcel data not loaded');
      return;
    }

    setState(() => _isUpdating = true);

    try {
      await MerchantNetwork().updateParcel(
        id: parcel!.id.toString(),
        phoneNumber: _phoneController.text.trim(),
        note: _noteController.text.trim(),
      );

      _showSuccess('Parcel updated successfully');
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) Get.back();
      });
    } catch (e) {
      _showError('Failed to update parcel');
      if (kDebugMode) print('Update error: $e');
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';

    if (phone.isEmpty) {
      return "Please enter phone number";
    }
    if (phone.length != 11) {
      return "Phone number must be 11 digits";
    }
    return null;
  }

  void _showError(String message) {
    if (!mounted) return;
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade600,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade600,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        elevation: 0,
        backgroundColor: UIColors.primaryColor,
        iconTheme: const IconThemeData(color: Colors.black),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          "Update Parcel",
          style: TextStyle(color: Colors.black),
        ),
      ),
      backgroundColor: UIColors.pageBackground,
      bottomNavigationBar: MerchantBottomBar(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildForm(),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel("Phone Number"),
            const SizedBox(height: 8),
            _buildPhoneField(),
            const SizedBox(height: 20),
            _buildLabel("Note"),
            const SizedBox(height: 8),
            _buildNoteField(),
            const SizedBox(height: 30),
            _buildUpdateButton(),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: ResponsiveFlutter.of(context).fontSize(2),
        color: UIColors.blackColor,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildPhoneField() {
    return Container(
      decoration: CustomDecoration().textFieldDecoration(),
      child: TextFormField(
        controller: _phoneController,
        validator: _validatePhone,
        keyboardType: TextInputType.phone,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          border: InputBorder.none,
          hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8)),
          hintText: "Enter phone number",
        ),
      ),
    );
  }

  Widget _buildNoteField() {
    return Container(
      height: 120,
      decoration: CustomDecoration().textFieldDecoration(),
      child: TextFormField(
        controller: _noteController,
        keyboardType: TextInputType.multiline,
        maxLines: null,
        textAlignVertical: TextAlignVertical.top,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.all(20),
          border: InputBorder.none,
          hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.8)),
          hintText: "Enter note (optional)",
        ),
      ),
    );
  }

  Widget _buildUpdateButton() {
    return SizedBox(
      width: double.infinity,
      child: Container(
        decoration: CustomDecoration().buttonDecoration(),
        child: TextButton(
          style: ButtonStyle(
            padding: WidgetStateProperty.all(
              const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
          onPressed: _isUpdating ? null : _updateParcel,
          child: _isUpdating
              ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
            ),
          )
              : Text(
            "Update",
            style: TextStyle(
              fontSize: ResponsiveFlutter.of(context).fontSize(2.2),
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}
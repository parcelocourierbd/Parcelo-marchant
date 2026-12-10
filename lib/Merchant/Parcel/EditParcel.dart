/*
Author: QuickTech IT
Author URI: http://quicktech-ltd.com;
Description: QuickTech IT maintain standard quality for Website and Creative Design
*/

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';
import '../../Models/ParcelDetailModel.dart';
import '../../Network/MerchantNetwork.dart';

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
      backgroundColor: AppTokens.bg,
      appBar: AppBar(
        backgroundColor: AppTokens.primary,
        foregroundColor: Colors.white,
        title: const Text('Update parcel', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: _isLoading ? const Center(child: CircularProgressIndicator()) : _buildForm(),
    );
  }

  Widget _buildForm() {
    return ListView(
      padding: const EdgeInsets.all(AppTokens.gap),
      children: [
        AppCard(
          child: Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (parcelId.isNotEmpty) ...[
                Text('CN#$parcelId',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 14),
              ],
              TextFormField(
                controller: _phoneController,
                validator: _validatePhone,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Recipient phone',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _noteController,
                keyboardType: TextInputType.multiline,
                minLines: 4,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isUpdating ? null : _updateParcel,
                  child: _isUpdating
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Update', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../design/app_theme.dart';
import '../../design/widgets.dart';

// ignore: camel_case_types
class QuickTechIT_TrackParcel extends StatefulWidget {
  const QuickTechIT_TrackParcel({super.key});

  @override
  State<QuickTechIT_TrackParcel> createState() => _TrackParcelState();
}

class _TrackParcelState extends State<QuickTechIT_TrackParcel> {
  final _ctl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _go() {
    final code = _ctl.text.trim();
    if (code.isEmpty) {
      setState(() => _error = 'Enter a tracking number');
      return;
    }
    setState(() => _error = null);
    Get.toNamed('/merchant/parcel/details/$code');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.bg,
      appBar: AppBar(
        backgroundColor: AppTokens.primary,
        foregroundColor: Colors.white,
        title: const Text('Track parcel', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.gap),
        children: [
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const CircleAvatar(
                radius: 26,
                backgroundColor: AppTokens.primarySoft,
                child: Icon(Icons.travel_explore, color: AppTokens.primary, size: 28),
              ),
              const SizedBox(height: 14),
              const Text('Where is my parcel?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('Enter the tracking number to see its full journey.',
                  style: TextStyle(color: AppTokens.textMuted)),
              const SizedBox(height: 16),
              TextField(
                controller: _ctl,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _go(),
                decoration: InputDecoration(
                  hintText: 'Tracking number',
                  errorText: _error,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(onPressed: _go, child: const Text('Track')),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

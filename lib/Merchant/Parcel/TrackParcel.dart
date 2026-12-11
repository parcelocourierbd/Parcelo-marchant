import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/parcel_store.dart';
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
    final recent = ParcelStore.instance.items.take(6).toList();
    return Scaffold(
      backgroundColor: AppTokens.bg,
      appBar: AppBar(
        backgroundColor: AppTokens.bg,
        foregroundColor: AppTokens.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('Track parcel', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppTokens.gap, 4, AppTokens.gap, 24),
        children: [
          Container(
            clipBehavior: Clip.antiAlias,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: const LinearGradient(
                colors: [Color(0xFF03402F), AppTokens.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Where is my parcel?',
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Type the tracking number to see every stop on its way.',
                  style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  const Icon(Icons.qr_code_scanner_rounded, color: AppTokens.textMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _ctl,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _go(),
                      decoration: const InputDecoration(
                        hintText: 'Tracking number',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _go,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
                    child: const Text('Track'),
                  ),
                ]),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_error!, style: const TextStyle(color: Color(0xFFFFD2D2), fontWeight: FontWeight.w600)),
                ),
            ]),
          ),
          if (recent.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(4, 20, 4, 8),
              child: Text('Your latest parcels', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            ),
            for (final r in recent)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  padding: const EdgeInsets.all(12),
                  onTap: () => Get.toNamed('/merchant/parcel/details/${r.trackingCode}'),
                  child: Row(children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: AppTokens.primarySoft, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.local_shipping_outlined, color: AppTokens.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(r.recipientName ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text('${r.trackingCode ?? ''}  •  ${StatusNames.title(r.status)}',
                            style: const TextStyle(color: AppTokens.textMuted, fontSize: 12.5)),
                      ]),
                    ),
                    const Icon(Icons.chevron_right, color: AppTokens.textMuted),
                  ]),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

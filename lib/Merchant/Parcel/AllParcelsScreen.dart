import 'package:flutter/material.dart';

import '../../design/app_theme.dart';
import '../Deliveries/DeliveriesTab.dart';

/// "All parcels" from the menu: the same list, search and filters as the
/// Deliveries tab, on its own page with a back button.
class AllParcelsScreen extends StatelessWidget {
  const AllParcelsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.bg,
      appBar: AppBar(
        backgroundColor: AppTokens.primary,
        foregroundColor: Colors.white,
        title: const Text('All parcels', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: const DeliveriesTab(),
    );
  }
}

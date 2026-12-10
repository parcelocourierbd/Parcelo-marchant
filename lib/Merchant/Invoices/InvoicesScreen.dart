import 'package:flutter/material.dart';

import '../../design/app_theme.dart';
import 'InvoicesTab.dart';

/// Old "Payments" route: the same invoices list as the Invoices tab.
class InvoicesScreen extends StatelessWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.bg,
      appBar: AppBar(
        backgroundColor: AppTokens.primary,
        foregroundColor: Colors.white,
        title: const Text('Invoices', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: const InvoicesTab(),
    );
  }
}

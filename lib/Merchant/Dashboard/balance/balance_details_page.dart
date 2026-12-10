import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../design/app_theme.dart';
import '../../../design/widgets.dart';
import 'balance_controller.dart';

class BalanceDetails extends StatefulWidget {
  const BalanceDetails({super.key});

  @override
  State<BalanceDetails> createState() => _BalanceDetailsState();
}

class _BalanceDetailsState extends State<BalanceDetails> {
  bool requesting = false;
  final BalanceController balanceController = Get.put(BalanceController());

  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  List<String> paymentList = ["Cash", "MFS", "Bank"];
  List<String> mBank = ["Bkash", "Nagad", "Rocket"];
  int selectedIndex = 0;
  int selectedMIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      balanceController.getMerchantBalance();
    });
  }

  void _toggleRequestSection() {
    setState(() {
      requesting = !requesting;
    });
  }

  Future<void> _handlePaymentRequest() async {
    String paymentMethod = paymentList[selectedIndex].toLowerCase();
    if (paymentMethod == "mfs") {
      paymentMethod = mBank[selectedMIndex].toLowerCase();
    }

    // Validate amount
    if (balanceController.balance.value.totalamount == null ||
        balanceController.balance.value.totalamount! <= 0) {
      Get.snackbar(
        'Error',
        'Invalid balance amount',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Show loading
    setState(() {
      requesting = false;
    });

    // Call the payment request function
    await balanceController.sendPaymentRequest(
      paymentMethod: paymentMethod,
      description: descriptionController.text.trim(),
      amount: balanceController.balance.value.totalamount.toString(),
      note: noteController.text.trim().isEmpty
          ? "No note"
          : noteController.text.trim(),
      context: context,
      parcelId: balanceController.balance.value.parcelIds ?? [],
    );

    // Clear fields after request
    descriptionController.clear();
    noteController.clear();
  }

  Widget _line(String label, String value, {bool strong = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [
          Expanded(
            child: Text(label,
                style: TextStyle(
                    color: strong ? AppTokens.text : AppTokens.textMuted,
                    fontWeight: strong ? FontWeight.w700 : FontWeight.w500)),
          ),
          Text('৳ $value',
              style: TextStyle(fontSize: strong ? 18 : 15, fontWeight: strong ? FontWeight.w800 : FontWeight.w600)),
        ]),
      );

  Widget _chip(String label, bool selected, VoidCallback onTap) => ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: AppTokens.primarySoft,
        onSelected: (_) => onTap(),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.bg,
      appBar: AppBar(
        backgroundColor: AppTokens.primary,
        foregroundColor: Colors.white,
        title: const Text('Balance', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Obx(() {
        if (balanceController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        final b = balanceController.balance.value;
        String v(dynamic x) => (x == null || x.toString() == 'null') ? '0' : x.toString();
        return RefreshIndicator(
          onRefresh: balanceController.getMerchantBalance,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppTokens.gap),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTokens.primaryDark, AppTokens.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppTokens.radius),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Your balance', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 6),
                  Text('৳ ${v(b.totalamount)}',
                      style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
                ]),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Balance details', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  _line('Amount delivered', v(b.delivered)),
                  _line('Payable delivery charge', v(b.deliverycharge)),
                  _line('COD charge', v(b.codcharge)),
                  const Divider(),
                  _line('Total', v(b.totalamount), strong: true),
                ]),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  OutlinedButton(
                    onPressed: _toggleRequestSection,
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                    child: Text(requesting ? 'Cancel request' : 'Request payment'),
                  ),
                  if (requesting) ...[
                    const SizedBox(height: 16),
                    const Text('Choose a method', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, children: [
                      for (var i = 0; i < paymentList.length; i++)
                        _chip(paymentList[i], selectedIndex == i, () => setState(() => selectedIndex = i)),
                    ]),
                    if (selectedIndex == 1) ...[
                      const SizedBox(height: 8),
                      Wrap(spacing: 8, children: [
                        for (var i = 0; i < mBank.length; i++)
                          _chip(mBank[i], selectedMIndex == i, () => setState(() => selectedMIndex = i)),
                      ]),
                    ],
                    const SizedBox(height: 14),
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Description', alignLabelWithHint: true),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: noteController,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Note', alignLabelWithHint: true),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _handlePaymentRequest,
                        child: const Text('Submit payment request',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ]),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      }),
    );
  }
}

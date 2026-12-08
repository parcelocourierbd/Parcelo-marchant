import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../GlobalUtils/UI_Colors.dart';
import '../../../GlobalUtils/custom_loader.dart';
import '../../../GlobalUtils/custom_text_field_with_icon.dart';
import '../../../GlobalUtils/row_title_widget.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: Text(
          'Balance Details',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: UIColors.primaryColor,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Obx(
            () => balanceController.isLoading.value
                ? CustomLoader(UIColors.primaryColor)
                : Column(
                    children: [
                      Text(
                        "Your Balance",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "${balanceController.balance.value.totalamount ?? "0"}",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Container(
                        width: Get.width,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Balance Details",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                              ),
                              const SizedBox(height: 15),
                              GestureDetector(
                                onTap: () {},
                                child: RowTitle(
                                  subTitle:
                                      balanceController
                                              .balance
                                              .value
                                              .delivered ==
                                          null
                                      ? "0"
                                      : balanceController
                                            .balance
                                            .value
                                            .delivered
                                            .toString(),
                                  title: 'Amount Delivered (0)',
                                ),
                              ),
                              const SizedBox(height: 10),
                              GestureDetector(
                                onTap: () {},
                                child: RowTitle(
                                  subTitle:
                                      balanceController
                                              .balance
                                              .value
                                              .deliverycharge ==
                                          null
                                      ? "0"
                                      : balanceController
                                            .balance
                                            .value
                                            .deliverycharge
                                            .toString(),
                                  title: 'Payable Delivery Charge (0)',
                                ),
                              ),
                              const SizedBox(height: 10),
                              RowTitle(
                                subTitle:
                                    balanceController.balance.value.codcharge ==
                                        null
                                    ? "0"
                                    : balanceController.balance.value.codcharge
                                          .toString(),
                                title: 'COD Charge',
                              ),
                              const SizedBox(height: 10),
                              RowTitle(
                                subTitle:
                                    balanceController
                                            .balance
                                            .value
                                            .totalamount ==
                                        null
                                    ? "0"
                                    : balanceController
                                          .balance
                                          .value
                                          .totalamount
                                          .toString(),
                                title: 'Total',
                              ),
                              const SizedBox(height: 15),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Container(
                        width: Get.width,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Toggle button for request section
                              InkWell(
                                onTap: _toggleRequestSection,
                                child: Container(
                                  width: Get.width,
                                  padding: const EdgeInsets.all(15.0),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: UIColors.primaryColor,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: Text(
                                      requesting
                                          ? "Cancel Request"
                                          : "Request For Payment",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: UIColors.primaryColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Request section
                              if (requesting) ...[
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Choose A Method",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      "Choose Bank or Mobile Banking payment",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: UIColors.primaryColor,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    SizedBox(
                                      height: Get.height / 7,
                                      child: GridView.builder(
                                        gridDelegate:
                                            const SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 2,
                                              mainAxisSpacing: 10.0,
                                              crossAxisSpacing: 10.0,
                                              childAspectRatio: 1.0,
                                              mainAxisExtent: 40,
                                            ),
                                        itemCount: paymentList.length,
                                        itemBuilder:
                                            (BuildContext context, int index) {
                                              return InkWell(
                                                onTap: () {
                                                  setState(() {
                                                    selectedIndex = index;
                                                  });
                                                  if (kDebugMode) {
                                                    print(
                                                      paymentList[selectedIndex],
                                                    );
                                                  }
                                                },
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color:
                                                        selectedIndex == index
                                                        ? UIColors.primaryColor
                                                        : Colors.white,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          4,
                                                        ),
                                                    border: Border.all(
                                                      color:
                                                          UIColors.primaryColor,
                                                    ),
                                                  ),
                                                  child: Center(
                                                    child: Text(
                                                      paymentList[index],
                                                      style: TextStyle(
                                                        color:
                                                            selectedIndex ==
                                                                index
                                                            ? Colors.white
                                                            : UIColors
                                                                  .primaryColor,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                      ),
                                    ),
                                    if (selectedIndex == 1) ...[
                                      const SizedBox(height: 5),
                                      SizedBox(
                                        height: Get.height / 8,
                                        child: GridView.builder(
                                          gridDelegate:
                                              const SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 2,
                                                mainAxisSpacing: 10.0,
                                                crossAxisSpacing: 10.0,
                                                childAspectRatio: 1.0,
                                                mainAxisExtent: 40,
                                              ),
                                          itemCount: mBank.length,
                                          itemBuilder:
                                              (
                                                BuildContext context,
                                                int index,
                                              ) {
                                                return InkWell(
                                                  onTap: () {
                                                    setState(() {
                                                      selectedMIndex = index;
                                                    });
                                                    if (kDebugMode) {
                                                      print(
                                                        mBank[selectedMIndex],
                                                      );
                                                    }
                                                  },
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color:
                                                          selectedMIndex ==
                                                              index
                                                          ? UIColors
                                                                .primaryColor
                                                          : Colors.white,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            4,
                                                          ),
                                                      border: Border.all(
                                                        color: UIColors
                                                            .primaryColor,
                                                      ),
                                                    ),
                                                    child: Center(
                                                      child: Text(
                                                        mBank[index],
                                                        style: TextStyle(
                                                          color:
                                                              selectedMIndex ==
                                                                  index
                                                              ? Colors.white
                                                              : UIColors
                                                                    .primaryColor,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 15),
                                    CustomTextFieldWithIcon(
                                      maxLines: 3,
                                      label: "Description",
                                      icon: Icons.note,
                                      controller: descriptionController,
                                      hintText: 'Description',
                                    ),
                                    const SizedBox(height: 10),
                                    CustomTextFieldWithIcon(
                                      maxLines: 3,
                                      label: "Note",
                                      icon: Icons.note,
                                      controller: noteController,
                                      hintText: "Note",
                                    ),
                                    const SizedBox(height: 15),

                                    // Submit button
                                    InkWell(
                                      onTap: _handlePaymentRequest,
                                      child: Container(
                                        width: Get.width,
                                        padding: const EdgeInsets.all(15.0),
                                        decoration: BoxDecoration(
                                          color: UIColors.primaryColor,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            "Submit Payment Request",
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

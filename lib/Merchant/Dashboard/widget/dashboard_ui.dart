import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:percelo_merchant/Merchant/Utils/kText.dart';
import '../../../GlobalUtils/UI_Colors.dart';
import '../../../Models/MerchantDashboardModel.dart';
import '../../../Network/MerchantNetwork.dart';
import '../../Utils/MerchantBottomBar.dart';
import '../../controller/quick_tech_parcel_controller.dart';
import '../QuickTechParcelTypeAllData.dart';
import '../balance/balance_details_page.dart';

class DashBoardUi extends StatefulWidget {
  const DashBoardUi({super.key});

  @override
  State<DashBoardUi> createState() => _DashBoardUiState();
}

class _DashBoardUiState extends State<DashBoardUi> {
  MerchantDashboardModel? dashboardModel;
  bool filterVisible = false;
  bool isLoading = false;

  final parcelController = Get.put(QuickTechParcelController());
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Color> colors = [
    Colors.blue,
    Colors.blueGrey,
    Colors.green,
    Colors.red,
    Colors.orange,
    Colors.lightBlue,
    Colors.blueAccent,
    Colors.green,
  ];

  @override
  void initState() {
    super.initState();
    getData();
  }

  Future<void> getData() async {
    if (isLoading) return;

    setState(() => isLoading = true);

    final value = await MerchantNetwork().getMerchantDashboardData(
      type: parcelController.selectedFilterValue.value,
      startDate: parcelController.selectedFromDate.value != null
          ? DateFormat('yyyy-MM-dd').format(parcelController.selectedFromDate.value!)
          : '',
      endDate: parcelController.selectedToDate.value != null
          ? DateFormat('yyyy-MM-dd').format(parcelController.selectedToDate.value!)
          : '',
    );


    if (mounted) {
      setState(() {
        dashboardModel = value;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: MerchantBottomBar(),
      key: scaffoldKey,
      appBar: AppBar(title: const Text("Dashboard")),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: dashboardModel == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
            children: [
              _buildFilterSection(),
              const SizedBox(height: 5),
              _buildParcelGrid(),
              const SizedBox(height: 20),
              _buildParcelSummaryGrid(),
            //  _buildBalanceCard(),
              SizedBox(height: 20,),
              Container(
                height: 150,
                width: Get.width,
                decoration: BoxDecoration(
                  color: UIColors.primaryColor.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(8)
                ),
                padding: EdgeInsets.symmetric(horizontal: 12,vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                 Expanded(
                   flex: 2,
                   child: Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                     KText(text: 'Delivered',fontSize: 20,),
                     KText(text: 'Canceled',fontSize: 20,),
                     KText(text: 'Pending',fontSize: 20,),
                       Container(
                         height: 1,
                         width: Get.width,
                         color: Colors.white.withValues(alpha: 0.4),
                       ),
                     KText(text: 'Total Amount',fontSize: 20,),
                   ],),
                 ),
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                      KText(text: '${dashboardModel?.deliverdparcelCount}',fontSize: 20,),
                      KText(text: '${dashboardModel?.cancelparcelCount}',fontSize: 20,),
                      KText(text: '${dashboardModel?.pendingparcelCount}',fontSize: 20,),
                        Container(
                          height: 1,
                          width: Get.width,
                          color: Colors.white.withValues(alpha: 0.4),
                        ),
                      KText(text: '${dashboardModel?.totalCount}',fontSize: 20,),
                    ],),
                  ),
                    Expanded(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          KText(text: '${dashboardModel?.deliveredParcelAmt}',fontSize: 20,),
                          KText(text: '${dashboardModel?.cancelParcelAmt}',fontSize: 20,),
                          KText(text: '${dashboardModel?.pendingParcelAmt}',fontSize: 20,),
                          Container(
                            height: 1,
                            width: Get.width,
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                          KText(text: '${dashboardModel?.totalAmt}',fontSize: 20,),
                        ],),
                    )
                ],),
              ),
              SizedBox(height: 30,),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => filterVisible = !filterVisible),
          child: Container(
            width: Get.width,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                const Text("Filter", style: TextStyle(fontWeight: FontWeight.w500, fontSize: 17)),
                const Spacer(),
                Icon(filterVisible ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, size: 30),
              ],
            ),
          ),
        ),
        Visibility(
          visible: filterVisible,
          maintainAnimation: true,
          maintainState: true,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                _buildFilterDropdown(),
                const SizedBox(height: 10),
                _buildDatePickers(),
                const SizedBox(height: 10),
                _buildFilterButton(),
                const Divider(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterDropdown() {
    return Container(
      height: 45,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        border: Border.all(),
      ),
      child: DropdownButtonHideUnderline(
        child: Obx(
              () => DropdownButton<String>(
            value: parcelController.selectedFilterValue.value,
            icon: const Icon(Icons.arrow_drop_down),
            isExpanded: true,
            onChanged: (String? newValue) async {
              if (newValue == null) return;
              parcelController.selectedFilterValue.value = newValue;
              await getData();
            },
            items: ['all', 'today', 'weekly', 'monthly']
                .map<DropdownMenuItem<String>>((String value) => DropdownMenuItem(
              value: value,
              child: Text(value),
            ))
                .toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildDatePickers() {
    return Obx(
          () => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildSingleDatePicker("Start Date", true, parcelController.selectedFromDate),
          _buildSingleDatePicker("End Date", false, parcelController.selectedToDate),
        ],
      ),
    );
  }

  Widget _buildSingleDatePicker(String label, bool isFromDate, Rxn<DateTime> selectedDate) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 5),
        Row(
          children: [
            GestureDetector(
              onTap: () => parcelController.pickDate(context, isFromDate: null),
              child: Container(
                height: 45,
                width: 135,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(),
                ),
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(selectedDate.value != null
                        ? '${selectedDate.value!.month}/${selectedDate.value!.day}/${selectedDate.value!.year}'
                        : 'mm/dd/yyyy'),
                    const Icon(Icons.calendar_today),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 4),
            if (selectedDate.value != null)
              GestureDetector(
                onTap: () => selectedDate.value = null,
                child: const Icon(Icons.cancel),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterButton() {
    return GestureDetector(
      onTap: () async => await getData(),
      child: Container(
        height: 45,
        width: Get.width,
        decoration: BoxDecoration(
          color: UIColors.primaryColor,
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Center(
          child: Text(
            'Filter',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
      ),
    );
  }

  Widget _buildParcelGrid() {
    final List<Map<String, dynamic>> parcels = [
      {"title": "In Review Parcel", "value": dashboardModel?.inreview ?? 0,"status":100},
      {"title": "Total parcel", "value": dashboardModel?.placepercel ?? 0},
      {"title": "Total pending", "value": dashboardModel?.pendingParcel ?? 0,"status":1},
      {"title": "Total Delivery", "value": dashboardModel?.deliveredParcel ?? 0,"status":7},
      {"title": "Partial Delivery", "value": dashboardModel?.partialDelivered ?? 0,"status":12},
      {"title": "Total cancel", "value": dashboardModel?.cancelParcel ?? 0,"status":8},
      {"title": "Returned to merchant", "value": dashboardModel?.returnmerchant ?? 0,"status":11},
      // {"title": "Waiting Approval Payment", "value": dashboardModel?.returnmerchant ?? 0,"status":11},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: parcels.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.4,
      ),
      itemBuilder: (context, index) {
        final item = parcels[index];
        return _buildReportCard(item['title'], item['value'], index,item["status"]);
      },
    );
  }

  Widget _buildParcelSummaryGrid() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: double.infinity,
        height: 75,
        decoration: BoxDecoration(
          color: Colors.blue,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Center(
          child: Column(

            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Amount Paid', style: TextStyle(color: Colors.black, fontSize: 21)),
              const SizedBox(height: 5),
              Text(
                dashboardModel?.merchantPaid.toString() ?? "0",
                style: const TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
            ],
          ),
        ),
      ),
    );
  }

/*  Widget _buildSummaryCard(String title, dynamic value) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: GestureDetector(
        onTap: () {
          // handle tap if needed
        },
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.redAccent, // <-- same as your balance card
            borderRadius: BorderRadius.circular(12.0),
          ),
          padding: const EdgeInsets.all(12),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value.toString(),
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }*/


  Widget _buildBalanceCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: GestureDetector(
        onTap: (){
          Get.to(()=>BalanceDetails());
        },
        child: Container(
          width: double.infinity,
          height: 75,
          decoration: BoxDecoration(
            color: Colors.redAccent,
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Center(
            child: Column(

              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Balance', style: TextStyle(color: Colors.black, fontSize: 21)),
                const SizedBox(height: 5),
                Text(
                  dashboardModel?.merchantUnpaid.toString() ?? "0",
                  style: const TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReportCard(String title, int value, int index,int? status) {
    return GestureDetector(
      onTap: () async {
        await parcelController.getDashboardParcel(
          startDate: parcelController.selectedFromDate.value != null
              ? DateFormat('yyyy-MM-dd').format(parcelController.selectedFromDate.value!)
              : null,
          endDate: parcelController.selectedToDate.value != null
              ? DateFormat('yyyy-MM-dd').format(parcelController.selectedToDate.value!)
              : null,
          statusId: status == null?'':status.toString()
        );
        Get.to(() => QuickTechDashboardParcelTypeScreen(title: title,));
      },
      child: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colors[index % colors.length],
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: colors[index % colors.length].withValues(alpha: 0.5),
              blurRadius: 4,
              offset: const Offset(4, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: TextStyle(color: Colors.black, fontSize: 16)),
            const SizedBox(height: 5),
            Text(value.toString(), style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

}

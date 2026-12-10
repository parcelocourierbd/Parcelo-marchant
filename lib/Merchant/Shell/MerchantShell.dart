import '../../core/notif_read.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../design/app_theme.dart';
import '../../Network/MerchantNetwork.dart';
import '../Deliveries/DeliveriesTab.dart';
import '../Home/DashboardTab.dart';
import '../Invoices/InvoicesTab.dart';
import '../Requests/RequestsTab.dart';
import '../Utils/quick_tech_exit_dialog.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/i18n.dart';
import '../../core/parcel_store.dart';
import '../../core/shell_nav.dart';
import '../notification/quick_tech_notification_screen.dart';

/// New 4-tab shell: Dashboard, Deliveries, Invoices, Requests.
/// Each tab body is a plain widget (no own Scaffold) supplied by the
/// screens built in the next steps. Existing routes are untouched.
class MerchantShell extends StatefulWidget {
  final int initialIndex;
  const MerchantShell({super.key, this.initialIndex = 0});

  @override
  State<MerchantShell> createState() => _MerchantShellState();
}

class _MerchantShellState extends State<MerchantShell> with WidgetsBindingObserver {
  late int _index = widget.initialIndex;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  // One widget per bottom-nav tab (no Scaffold of their own).
  late final List<Widget> _tabs = const [
    DashboardTab(),
    DeliveriesTab(),
    InvoicesTab(),
    RequestsTab(),
  ];

  void _openHelp() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.call),
            title: Text(I18n.tr('Call hotline')),
            subtitle: const Text('01823403503'),
            onTap: () {
              Navigator.pop(c);
              launchUrl(Uri.parse('tel:+8801823403503'));
            },
          ),
          ListTile(
            leading: const Icon(Icons.support_agent),
            title: Text(I18n.tr('Open support form')),
            onTap: () {
              Navigator.pop(c);
              Get.toNamed('/merchant/support');
            },
          ),
        ]),
      ),
    );
  }

  void _onNav() {
    if (mounted && ShellNav.tab.value != _index) setState(() => _index = ShellNav.tab.value);
  }

  @override
  void initState() {
    super.initState();
    ShellNav.tab.value = _index;
    ShellNav.tab.addListener(_onNav);
    WidgetsBinding.instance.addObserver(this);
    ParcelStore.instance.startAutoRefresh();
    _refreshBadge();
    _badgeTimer = Timer.periodic(const Duration(minutes: 1), (_) => _refreshBadge());
  }

  Timer? _badgeTimer;

  Future<void> _refreshBadge() async {
    try {
      await MerchantNetwork().getNotificationData();
      if (mounted) setState(() {});
    } catch (_) {}
  }

  /// Coming back to the app: pull fresh data straight away.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ParcelStore.instance.refreshRecent();
      _refreshBadge();
    }
  }

  @override
  void dispose() {
    ShellNav.tab.removeListener(_onNav);
    WidgetsBinding.instance.removeObserver(this);
    _badgeTimer?.cancel();
    ParcelStore.instance.stopAutoRefresh();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.light(),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          if (_index != 0) {
            setState(() => _index = 0);
            return;
          }
          if (await QuickTechExitDialog.show(context)) SystemNavigator.pop();
        },
        child: Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: Image.asset('assets/images/parcelo_logo.png', height: 34,
            errorBuilder: (_, __, ___) => const Text('Parcelo')),
        actions: [
          IconButton(
            onPressed: () => Get.to(() => const NotificationScreen()),
            icon: ValueListenableBuilder<int>(
              valueListenable: NotifRead.count,
              builder: (_, n, __) => Badge(
                isLabelVisible: n > 0,
                label: Text('$n'),
                child: const Icon(Icons.notifications_none),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 4),
            child: ElevatedButton.icon(
              onPressed: () => Get.toNamed('/merchant/order/new'),
              icon: const Icon(Icons.add, size: 18),
              label: Text(I18n.tr('Order')),
              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
            ),
          ),
        ],
      ),
      drawer: const _ShellDrawer(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTokens.primary,
        foregroundColor: Colors.white,
        onPressed: _openHelp,
        child: const Icon(Icons.chat_bubble_outline),
      ),
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          ShellNav.tab.value = i;
          setState(() => _index = i);
        },
        indicatorColor: AppTokens.primarySoft,
        destinations: [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: I18n.tr('Dashboard')),
          NavigationDestination(
              icon: Icon(Icons.local_shipping_outlined),
              selectedIcon: Icon(Icons.local_shipping),
              label: I18n.tr('Deliveries')),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: I18n.tr('Invoices')),
          NavigationDestination(
              icon: Icon(Icons.assignment_return_outlined),
              selectedIcon: Icon(Icons.assignment_return),
              label: I18n.tr('Requests')),
        ],
      ),
    )));
  }
}

/// Side menu. Entries point at routes that already exist in main.dart.
class _ShellDrawer extends StatelessWidget {
  const _ShellDrawer();

  @override
  Widget build(BuildContext context) {
    final box = GetStorage();
    final name = (box.read('companyName') ?? box.read('userName') ?? '')
        .toString();
    Widget item(IconData i, String t, String route) => ListTile(
          leading: Icon(i),
          title: Text(t),
          onTap: () {
            Get.back();
            Get.toNamed(route);
          },
        );
    return Drawer(
      child: SafeArea(
        child: Column(children: [
          ListTile(
            title: Text(name.isEmpty ? I18n.tr('My account') : name,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(I18n.tr('View profile')),
            trailing: TextButton(
              onPressed: () => I18n.toggle(),
              child: Text(I18n.isBn ? 'EN' : 'বাংলা'),
            ),
            onTap: () {
              Get.back();
              Get.toNamed('/merchant/profile');
            },
          ),
          const Divider(),
          item(Icons.storefront_outlined, I18n.tr('Stores'), '/merchant/stores'),
          item(Icons.emoji_events_outlined, I18n.tr('Mission'), '/merchant/mission'),
          item(Icons.inventory_2_outlined, I18n.tr('All parcels'), '/merchant/parcel/list'),
          item(Icons.travel_explore, I18n.tr('Track parcel'), '/merchant/parcel/track'),
          item(Icons.local_shipping_outlined, I18n.tr('Pickups'), '/merchant/pickup/list'),
          ListTile(
            leading: const Icon(Icons.payments_outlined),
            title: Text(I18n.tr('Payments')),
            onTap: () {
              Get.back();
              ShellNav.tab.value = 2; // Invoices tab
            },
          ),
          item(Icons.sell_outlined, I18n.tr('Pricing'), '/merchant/pricing'),
          item(Icons.map_outlined, I18n.tr('Coverage areas'), '/merchant/coverage'),
          item(Icons.help_outline, I18n.tr('Help center'), '/merchant/support'),
          item(Icons.settings_outlined, I18n.tr('Settings'), '/merchant/settings'),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(I18n.tr('Log out')),
            onTap: () => MerchantNetwork().logout(),
          ),
        ]),
      ),
    );
  }
}

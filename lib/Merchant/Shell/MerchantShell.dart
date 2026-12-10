import '../../core/dark_mode.dart';
import '../More/more_screens.dart';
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
        title: DarkSafe(
          child: Image.asset('assets/images/parcelo_logo.png', height: 34,
              errorBuilder: (_, __, ___) => const Text('Parcelo')),
        ),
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

/// Side menu: Manage (main areas) and Quick links (everything else).
class _ShellDrawer extends StatelessWidget {
  const _ShellDrawer();

  static const _fb = 'https://www.facebook.com/share/g/1ACWwtP68h/';

  @override
  Widget build(BuildContext context) {
    final box = GetStorage();
    final name = (box.read('companyName') ?? box.read('userName') ?? '').toString();

    Widget section(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
          child: Text(t,
              style: const TextStyle(
                  color: AppTokens.textMuted, fontWeight: FontWeight.w700, fontSize: 13.5)),
        );

    Widget item(IconData i, String t, VoidCallback onTap, {bool selected = false}) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 1),
          child: ListTile(
            dense: true,
            visualDensity: const VisualDensity(vertical: 0),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            tileColor: selected ? AppTokens.primarySoft : null,
            leading: Icon(i, color: selected ? AppTokens.primary : AppTokens.text),
            title: Text(t,
                style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? AppTokens.primaryDark : AppTokens.text)),
            onTap: () {
              Get.back();
              onTap();
            },
          ),
        );

    Widget route(IconData i, String t, String r, {Object? args}) =>
        item(i, I18n.tr(t), () => Get.toNamed(r, arguments: args));

    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Row(children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    Get.back();
                    Get.toNamed('/merchant/profile');
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTokens.border),
                    ),
                    child: Row(children: [
                      Container(
                        width: 46,
                        height: 46,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                            color: AppTokens.primarySoft, borderRadius: BorderRadius.circular(10)),
                        child: DarkSafe(child: Image.asset('assets/images/parcelo_logo.png', fit: BoxFit.contain)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(name.isEmpty ? I18n.tr('My account') : name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                          Text(I18n.tr('View profile'),
                              style: const TextStyle(color: AppTokens.textMuted, fontSize: 13)),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => I18n.toggle(),
                child: Container(
                  height: 68,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                      color: AppTokens.bg, borderRadius: BorderRadius.circular(14)),
                  child: Center(
                    child: Text(I18n.isBn ? 'EN' : 'বাংলা',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ),
            ]),
          ),
          const Divider(height: 1),
          Expanded(
            child: ValueListenableBuilder<int>(
              valueListenable: ShellNav.tab,
              builder: (_, tab, __) => ListView(padding: EdgeInsets.zero, children: [
                section(I18n.tr('Manage')),
                item(Icons.grid_view_rounded, I18n.tr('Dashboard'), () => ShellNav.tab.value = 0,
                    selected: tab == 0),
                item(Icons.local_shipping_rounded, I18n.tr('Deliveries'), () => ShellNav.tab.value = 1,
                    selected: tab == 1),
                item(Icons.receipt_long_outlined, I18n.tr('Invoices'), () => ShellNav.tab.value = 2,
                    selected: tab == 2),
                route(Icons.storefront_outlined, 'Stores', '/merchant/stores'),
                item(Icons.description_outlined, I18n.tr('Requests'), () => ShellNav.tab.value = 3,
                    selected: tab == 3),
                route(Icons.emoji_events_outlined, 'Mission', '/merchant/mission'),
                route(Icons.help_outline, 'Help Centers', '/merchant/support'),
                const Padding(padding: EdgeInsets.only(top: 8), child: Divider(height: 1)),
                section(I18n.tr('Quick Links')),
                item(Icons.facebook_outlined, I18n.tr('Facebook Group'), () => openLink(_fb)),
                route(Icons.add_business_outlined, 'Create Store', '/merchant/stores', args: 'new'),
                route(Icons.sell_outlined, 'Pricing Plan', '/merchant/pricing'),
                route(Icons.groups_2_outlined, 'Operators', '/merchant/operators'),
                route(Icons.map_outlined, 'Coverage Area', '/merchant/coverage'),
                route(Icons.headset_mic_outlined, 'Report Issue', '/merchant/support'),
                route(Icons.credit_card_outlined, 'Payment Info', '/merchant/settings'),
                route(Icons.percent_rounded, 'Promo', '/merchant/promo'),
                route(Icons.shopping_bag_outlined, 'Packaging Poly', '/merchant/packaging'),
                route(Icons.code_rounded, "Developer's API", '/merchant/developer-api'),
                const Divider(height: 1),
                item(Icons.logout, I18n.tr('Log Out'), () => MerchantNetwork().logout()),
                const SizedBox(height: 12),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

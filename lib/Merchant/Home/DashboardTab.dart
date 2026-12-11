import '../../core/widget_sync.dart';
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../Models/MerchantDashboardModel.dart';
import '../../core/i18n.dart';
import '../../core/parcel_store.dart';
import '../../core/shell_nav.dart';
import '../../Models/ParcelModel.dart';
import '../../Network/MerchantNetwork.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';
import '../Dashboard/balance/balance_controller.dart';
import '../Dashboard/balance/balance_details_page.dart';
import '../../Models/PaymentModel.dart';
import '../Invoices/invoice_repo.dart';

/// Dashboard tab body. Real data from:
///   GET api/merchant/dashboard/report?filter=&startdate=&enddate=
///   GET api/merchant/slider
///   payments endpoints (latest invoice)
class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  static const _filters = {
    'all': 'All time',
    'today': 'Today',
    'weekly': 'This week',
    'monthly': 'This month',
  };

  MerchantDashboardModel? _data;
  bool _loading = true;
  bool _failed = false;
  String _filter = 'all';
  final _store = ParcelStore.instance;
  DateTimeRange? _range;
  List<String> _banners = [];
  bool _bannerHidden = false;
  Future<InvoiceSummary?>? _lastInvoice;
  DateTime? _updated;
  String? _bankLine;
  // All-time balance from /api/merchant/balance (not date filtered).
  num? _due;
  num? _paidAll;
  final _num = NumberFormat.decimalPattern();

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStore);
    _refresh();
    // Balance and the last invoice change on the server without the parcel
    // list changing, so refresh them quietly every minute.
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      _loadBalance();
      if (mounted) setState(() => _lastInvoice = _loadLastInvoice());
    });
  }

  Timer? _timer;

  void _onStore() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    _store.removeListener(_onStore);
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    final net = MerchantNetwork();
    _loadBank();
    _loadBalance();
    final results = await Future.wait([
      net.getMerchantDashboardData(type: 'all'),
      net.fetchSliderImages(),
      _store.loadAll(force: true),
    ]);
    if (!mounted) return;
    setState(() {
      _data = results[0] as MerchantDashboardModel?;
      _banners = results[1] as List<String>;
      _failed = _store.items.isEmpty;
      _loading = false;
      _updated = DateTime.now();
      _lastInvoice = _loadLastInvoice();
    });
  }

  Future<void> _loadBalance() async {
    try {
      final c = BalanceController();
      await c.getMerchantBalance();
      final b = c.balance.value;
      if (!mounted) return;
      setState(() {
        _due = num.tryParse(b.merchantdue ?? '') ?? b.totalamount;
        GetStorage().write('widgetDue', _due);
        WidgetSync.update();
        _paidAll = num.tryParse(b.merchantPaid ?? '');
      });
    } catch (_) {}
  }

  Future<void> _loadBank() async {
    try {
      final u = await MerchantNetwork().getUserData();
      final bank = (u.nameOfBank ?? '').toString().trim();
      final ac = (u.bankAcNo ?? '').toString().trim();
      if (bank.isEmpty && ac.isEmpty) {
        if (mounted) setState(() {});
        return;
      }
      final tail = ac.length > 4 ? ac.substring(ac.length - 4) : ac;
      if (mounted) setState(() => _bankLine = 'To $bank ${ac.isEmpty ? '' : '••••$tail'}'.trim());
    } catch (_) {}
  }

  /// The newest invoice. The API does not promise an order, so every page is
  /// read and the invoice with the latest date (then highest id) wins.
  Future<InvoiceSummary?> _loadLastInvoice() async {
    try {
      final repo = InvoiceRepo.instance;
      final all = <PaymentModel>[];
      final first = await repo.page(0);
      all.addAll(first);
      final step = first.length;
      var offset = step;
      var guard = 0;
      while (step > 0 && guard++ < 60) {
        final pg = await repo.page(offset);
        if (pg.isEmpty) break;
        final known = all.map((e) => e.id).toSet();
        final fresh = pg.where((e) => !known.contains(e.id)).toList();
        if (fresh.isEmpty) break;
        all.addAll(fresh);
        if (pg.length < step) break;
        offset += step;
      }
      if (all.isEmpty) return null;
      DateTime when(PaymentModel p) =>
          DateTime.tryParse(p.createdAt ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
      all.sort((a, b) {
        final c = when(b).compareTo(when(a));
        return c != 0 ? c : (b.id ?? 0).compareTo(a.id ?? 0);
      });
      return await repo.summary(all.first);
    } catch (_) {
      return null;
    }
  }

  String _money(num? v) => '৳${_num.format(v ?? 0)}';

  String get _userName {
    final n = (GetStorage().read('userName') ?? '').toString().trim();
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    final rows = _store.items.where(_inPeriod).toList();
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(AppTokens.gap, 10, AppTokens.gap, 24),
        children: [
          _hero(rows, d),
          const SizedBox(height: 14),
          _quickActions(),
          const SizedBox(height: 14),
          if (_banners.isNotEmpty && !_bannerHidden) _bannerCarousel(),
          _filterRow(),
          const SizedBox(height: 14),
          if (_loading && _store.items.isEmpty)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
          else if (_failed)
            AppCard(
              child: Column(children: [
                const Text('Could not load the dashboard.', style: TextStyle(color: AppTokens.danger)),
                TextButton(onPressed: _refresh, child: const Text('Retry')),
              ]),
            )
          else ...[
            if (d != null) _pendingActions(d),
            _insightCard(),
            const SizedBox(height: 14),
            _paymentsCard(d),
          ],
          if ((_store.updated ?? _updated) != null)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Center(
                child: Text(
                    'Updated ${DateFormat('hh:mm a').format((_store.updated ?? _updated)!)} · refreshes automatically',
                    style: const TextStyle(color: AppTokens.textMuted, fontSize: 12)),
              ),
            ),
        ],
      ),
    );
  }

  bool _isDelivered(String title) {
    final t = title.toLowerCase();
    return t.contains('deliver') && !t.contains('hub') && !t.contains('assign') && !t.contains('partial');
  }

  // ---- hero --------------------------------------------------------------
  Widget _hero(List<Parcels> rows, MerchantDashboardModel? d) {
    final total = rows.length;
    final delivered = rows.where((p) => _isDelivered(StatusNames.title(p.status))).length;
    final rate = total == 0 ? 0 : (delivered / total * 100);
    final name = _userName;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFF03402F), AppTokens.primaryDark, AppTokens.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: AppTokens.primary.withValues(alpha: 0.28), blurRadius: 18, offset: const Offset(0, 8)),
        ],
      ),
      child: Stack(children: [
        // decorative rings + the red "speed line" from the logo
        Positioned(
          right: -50,
          top: -50,
          child: Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.10), width: 26),
            ),
          ),
        ),
        Positioned(
          right: 30,
          bottom: -70,
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.05)),
          ),
        ),
        Positioned(
          left: 0,
          top: 22,
          child: Container(
            width: 5,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFFF42B45),
              borderRadius: BorderRadius.horizontal(right: Radius.circular(4)),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 18, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name.isEmpty ? 'Welcome back' : 'Hello, $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            Text(I18n.tr('Upcoming payment'),
                style: const TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 2),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(_money(_due ?? d?.merchantUnpaid),
                      style: const TextStyle(
                          color: Colors.white, fontSize: 38, fontWeight: FontWeight.w800, height: 1.1)),
                ),
              ),
              const SizedBox(width: 10),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                child: InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () => Get.to(() => BalanceDetails()),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('Details',
                          style: TextStyle(color: AppTokens.primaryDark, fontWeight: FontWeight.w700)),
                      SizedBox(width: 2),
                      Icon(Icons.arrow_forward_rounded, size: 16, color: AppTokens.primaryDark),
                    ]),
                  ),
                ),
              ),
            ]),
            if (_bankLine != null) ...[
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.account_balance_outlined, size: 14, color: Colors.white60),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(_bankLine!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white60, fontSize: 12.5)),
                ),
              ]),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(children: [
                _heroStat(_num.format(total), I18n.tr('Total orders')),
                _heroDivider(),
                _heroStat(_num.format(delivered), I18n.tr('Delivered')),
                _heroDivider(),
                _heroStat('${rate.toStringAsFixed(rate == rate.roundToDouble() ? 0 : 1)}%', 'Success rate'),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _heroDivider() => Container(width: 1, height: 30, color: Colors.white24);

  Widget _heroStat(String value, String label) => Expanded(
        child: Column(children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 2),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
        ]),
      );

  // ---- quick actions -----------------------------------------------------
  Widget _quickActions() {
    final items = <(IconData, String, Color, VoidCallback)>[
      (Icons.add_box_rounded, 'New order', AppTokens.primary, () => Get.toNamed('/merchant/order/new')),
      (Icons.location_searching_rounded, 'Track', AppTokens.info, () => Get.toNamed('/merchant/parcel/track')),
      (Icons.two_wheeler_rounded, 'Pickups', AppTokens.accent, () => Get.toNamed('/merchant/pickup/list')),
      (Icons.receipt_long_rounded, 'Invoices', const Color(0xFF8B5CF6), () => ShellNav.tab.value = 2),
      (Icons.sell_rounded, 'Pricing', const Color(0xFFE8738A), () => Get.toNamed('/merchant/pricing')),
      (Icons.map_rounded, 'Coverage', const Color(0xFF0EA5A4), () => Get.toNamed('/merchant/coverage')),
    ];
    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final it = items[i];
          return InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: it.$4,
            child: Container(
              width: 76,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppTokens.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTokens.border),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: it.$3.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(it.$1, color: it.$3, size: 22),
                ),
                const SizedBox(height: 6),
                Text(I18n.tr(it.$2),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            ),
          );
        },
      ),
    );
  }

  // ---- payments ----------------------------------------------------------
  Widget _paymentsCard(MerchantDashboardModel? d) {
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(
            child: Text('Payments', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ),
          TextButton(
            onPressed: () => ShellNav.tab.value = 2,
            child: const Text('All invoices'),
          ),
        ]),
        _payRow(Icons.check_circle_rounded, AppTokens.primary, I18n.tr('Amount paid'),
            'Paid out to you so far', _money(_paidAll ?? d?.merchantPaid)),
        const Divider(height: 22),
        FutureBuilder<InvoiceSummary?>(
          future: _lastInvoice,
          builder: (context, snap) {
            final s = snap.data;
            String value = '...';
            String sub = '';
            if (snap.connectionState == ConnectionState.done) {
              if (s == null) {
                value = '—';
                sub = 'No invoices yet';
              } else {
                value = _money(s.receivable);
                final dt = DateTime.tryParse(s.payment.createdAt ?? '');
                sub = 'Invoice #${s.payment.id}${dt == null ? '' : ' · ${DateFormat('dd MMM, yyyy').format(dt)}'}';
              }
            }
            return _payRow(Icons.receipt_long_rounded, const Color(0xFF8B5CF6), I18n.tr('Last invoice'), sub, value);
          },
        ),
      ]),
    );
  }

  Widget _payRow(IconData icon, Color c, String title, String sub, String value) {
    return Row(children: [
      Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(13)),
        child: Icon(icon, color: c),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          if (sub.isNotEmpty)
            Text(sub, style: const TextStyle(color: AppTokens.textMuted, fontSize: 12.5)),
        ]),
      ),
      Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
    ]);
  }

  Widget _bannerCarousel() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Stack(children: [
        CarouselSlider(
          options: CarouselOptions(height: 150, autoPlay: true, viewportFraction: 1),
          items: _banners
              .map((u) => ClipRRect(
                    borderRadius: BorderRadius.circular(AppTokens.radius),
                    child: Image.network(u, fit: BoxFit.cover, width: double.infinity,
                        errorBuilder: (_, __, ___) => Container(color: AppTokens.primarySoft)),
                  ))
              .toList(),
        ),
        Positioned(
          right: 6,
          top: 6,
          child: InkWell(
            onTap: () => setState(() => _bannerHidden = true),
            child: const CircleAvatar(radius: 14, backgroundColor: Colors.white, child: Icon(Icons.close, size: 16)),
          ),
        ),
      ]),
    );
  }

  Widget _filterRow() {
    Widget pill(String label, bool on, VoidCallback tap, {IconData? icon}) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, size: 16, color: on ? Colors.white : AppTokens.textMuted), const SizedBox(width: 5)],
              Text(label),
            ]),
            selected: on,
            showCheckmark: false,
            onSelected: (_) => tap(),
            selectedColor: AppTokens.primary,
            backgroundColor: AppTokens.surface,
            side: BorderSide(color: on ? AppTokens.primary : AppTokens.border),
            labelStyle: TextStyle(
                color: on ? Colors.white : AppTokens.text, fontWeight: FontWeight.w600, fontSize: 13),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Overview', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      SizedBox(
        child: SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            reverse: false,
            children: [
              for (final e in _filters.entries)
                pill(e.value, _range == null && _filter == e.key, () => setState(() {
                      _filter = e.key;
                      _range = null;
                    })),
              pill(
                _range == null
                    ? 'Custom'
                    : '${DateFormat('dd MMM').format(_range!.start)} - ${DateFormat('dd MMM').format(_range!.end)}',
                _range != null,
                () async {
                  final r = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                    initialDateRange: _range,
                  );
                  if (r != null) setState(() => _range = r);
                },
                icon: Icons.date_range,
              ),
            ],
          ),
        ),
      ),
    ]);
  }

  bool _inPeriod(Parcels p) {
    final dt = DateTime.tryParse(p.createdAt ?? '');
    if (_range == null && _filter == 'all') return true;
    if (dt == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (_range != null) {
      final start = DateTime(_range!.start.year, _range!.start.month, _range!.start.day);
      final end = DateTime(_range!.end.year, _range!.end.month, _range!.end.day, 23, 59, 59);
      return !dt.isBefore(start) && !dt.isAfter(end);
    }
    switch (_filter) {
      case 'today':
        return !dt.isBefore(today);
      case 'weekly':
        return !dt.isBefore(today.subtract(Duration(days: now.weekday - 1)));
      case 'monthly':
        return dt.year == now.year && dt.month == now.month;
      default:
        return true;
    }
  }

  static const _palette = [
    Color(0xFF0EA5A4),
    Color(0xFF6366F1),
    Color(0xFF8B5CF6),
    Color(0xFFF59E0B),
    Color(0xFF0284C7),
    Color(0xFFB45309),
    Color(0xFF14B8A6),
    Color(0xFF64748B),
  ];

  Color _colorFor(String title, int i) {
    final t = title.toLowerCase();
    if (t.contains('partial')) return const Color(0xFF7CC4A8);
    if (t.contains('deliver') && !t.contains('hub') && !t.contains('assign')) return AppTokens.primary;
    if (t.contains('cancel')) return AppTokens.danger;
    if (t.contains('return')) return const Color(0xFFE8738A);
    if (t.contains('hold')) return const Color(0xFFFF8A00);
    if (t.contains('pending')) return AppTokens.info;
    return _palette[i % _palette.length];
  }

  /// Counts every parcel by its status, exactly like the web panel does.
  Widget _insightCard() {
    final rows = _store.items.where(_inPeriod).toList();
    final byTitle = <String, List<Parcels>>{};
    final order = <String, int>{};
    for (final p in rows) {
      final t = StatusNames.title(p.status);
      byTitle.putIfAbsent(t, () => []).add(p);
      order.putIfAbsent(t, () => int.tryParse(p.status ?? '') ?? 9999);
    }
    final titles = byTitle.keys.toList()..sort((a, b) => order[a]!.compareTo(order[b]!));
    num codOf(List<Parcels> l) => l.fold<num>(0, (s, p) => s + (num.tryParse(p.cod ?? '') ?? 0));
    // Cancelled parcels have COD 0 on the server; show what they were worth.
    num amountOf(String title, List<Parcels> l) => l.fold<num>(0, (s, p) {
          final cod = num.tryParse(p.cod ?? '') ?? 0;
          return s + (cod > 0 ? cod : _store.codBeforeCancel(p.trackingCode, p.cod));
        });
    final parts = <_Slice>[
      for (var i = 0; i < titles.length; i++)
        _Slice(titles[i], byTitle[titles[i]]!.length, _colorFor(titles[i], i),
            amount: titles[i].toLowerCase().contains('cancel')
                ? amountOf(titles[i], byTitle[titles[i]]!)
                : codOf(byTitle[titles[i]]!)),
    ];
    final total = rows.length;
    final totalAmt = codOf(rows);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _trendCard(rows, total, totalAmt),
      const SizedBox(height: 18),
      const Text('Parcels by status', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      if (total > 0) _statusBar(parts, total),
      const SizedBox(height: 12),
      // One tile per status, two per row.
      LayoutBuilder(builder: (context, c) {
        final w = (c.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [for (final p in parts) SizedBox(width: w, height: 112, child: _statusTile(p, total))],
        );
      }),
    ]);
  }

  // ---- orders trend ------------------------------------------------------
  /// Buckets for the line chart: label + number of orders created in it.
  List<MapEntry<String, int>> _buckets(List<Parcels> rows) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dated = [
      for (final p in rows)
        if (DateTime.tryParse(p.createdAt ?? '') != null) DateTime.parse(p.createdAt!)
    ];
    int countIn(DateTime from, DateTime to) =>
        dated.where((d) => !d.isBefore(from) && d.isBefore(to)).length;
    final f = DateFormat('d MMM');

    // Equal day-slices between two dates (inclusive).
    List<MapEntry<String, int>> slices(DateTime start, DateTime endIncl, int n) {
      final days = endIncl.difference(start).inDays + 1;
      final size = (days / n).ceil();
      final out = <MapEntry<String, int>>[];
      for (var from = start; !from.isAfter(endIncl); from = from.add(Duration(days: size))) {
        var last = from.add(Duration(days: size - 1));
        if (last.isAfter(endIncl)) last = endIncl;
        final label = from == last ? f.format(from) : '${DateFormat('d').format(from)}–${f.format(last)}';
        out.add(MapEntry(label, countIn(from, last.add(const Duration(days: 1)))));
      }
      return out;
    }

    List<MapEntry<String, int>> months(DateTime first, DateTime last) {
      final out = <MapEntry<String, int>>[];
      var m = DateTime(first.year, first.month);
      while (!m.isAfter(last)) {
        final next = DateTime(m.year, m.month + 1);
        out.add(MapEntry(DateFormat('MMM yy').format(m), countIn(m, next)));
        m = next;
      }
      return out.length > 8 ? out.sublist(out.length - 8) : out;
    }

    if (_range != null) {
      final s0 = DateTime(_range!.start.year, _range!.start.month, _range!.start.day);
      final e0 = DateTime(_range!.end.year, _range!.end.month, _range!.end.day);
      final days = e0.difference(s0).inDays + 1;
      if (days > 62) return months(s0, e0);
      return slices(s0, e0, days <= 7 ? days : 6);
    }
    switch (_filter) {
      case 'today':
        return [
          for (var h = 0; h < 24; h += 6)
            MapEntry('${h.toString().padLeft(2, '0')}–${(h + 6).toString().padLeft(2, '0')}h',
                countIn(today.add(Duration(hours: h)), today.add(Duration(hours: h + 6)))),
        ];
      case 'weekly':
        return slices(today.subtract(Duration(days: now.weekday - 1)), today, 7);
      case 'monthly':
        final first = DateTime(now.year, now.month);
        final lastDay = DateTime(now.year, now.month + 1, 0);
        return slices(first, lastDay, 4);
      default:
        if (dated.isEmpty) return [];
        final first = dated.reduce((a, b) => a.isBefore(b) ? a : b);
        return months(first, now);
    }
  }

  Widget _trendCard(List<Parcels> rows, int total, num totalAmt) {
    final data = _buckets(rows);
    return Container(
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius),
        border: Border.all(color: AppTokens.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.show_chart, color: AppTokens.primary),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Orders trend', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              ),
              StatusChip('Value ${_money(totalAmt)}', tone: ChipTone.success),
            ]),
            const SizedBox(height: 10),
            if (data.length < 2)
              const SizedBox(
                height: 80,
                child: Center(child: Text('Not enough data for a trend yet.', style: TextStyle(color: AppTokens.textMuted))),
              )
            else
              SizedBox(
                height: 210,
                width: double.infinity,
                child: CustomPaint(painter: _TrendPainter(data)),
              ),
          ]),
        ),
      ]),
    );
  }

  Widget _statusBar(List<_Slice> parts, int total) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 12,
        child: Row(children: [
          for (final p in parts)
            Expanded(
              flex: math.max(1, (p.value / total * 1000).round()),
              child: Container(color: p.color),
            ),
        ]),
      ),
    );
  }

  Widget _statusTile(_Slice p, int total) {
    final pct = total == 0 ? 0.0 : p.value / total * 100;
    return InkWell(
      borderRadius: BorderRadius.circular(AppTokens.radius),
      onTap: () => ShellNav.tab.value = 1,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Color.alphaBlend(p.color.withValues(alpha: 0.07), AppTokens.surface),
          borderRadius: BorderRadius.circular(AppTokens.radius),
          border: Border.all(color: p.color.withValues(alpha: 0.35)),
        ),
        child: Row(children: [
          Container(width: 5, color: p.color),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 10, 10),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(p.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                    Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('${p.value}',
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, height: 1)),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text('${pct.toStringAsFixed(pct == pct.roundToDouble() ? 0 : 1)}%',
                            style: TextStyle(fontSize: 12.5, color: p.color, fontWeight: FontWeight.w700)),
                      ),
                    ]),
                    Text(p.amount != null ? _money(p.amount) : ' ',
                        style: const TextStyle(color: AppTokens.textMuted, fontSize: 13)),
                  ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _pendingActions(MerchantDashboardModel d) {
    final returns = d.returnPending ?? 0;
    if (returns == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Pending actions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          InkWell(
            onTap: () => ShellNav.tab.value = 3,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppTokens.warnSoft, borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                const Icon(Icons.assignment_return_outlined, color: AppTokens.accent),
                const SizedBox(width: 10),
                Expanded(child: Text('$returns return requested', style: const TextStyle(fontWeight: FontWeight.w600))),
                const Icon(Icons.chevron_right),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Slice {
  final String label;
  final int value;
  final Color color;
  final num? amount;
  _Slice(this.label, this.value, this.color, {this.amount});
}

/// Smooth area/line chart with a value bubble above every point.
class _TrendPainter extends CustomPainter {
  final List<MapEntry<String, int>> data;
  _TrendPainter(this.data);

  TextPainter _text(String t, double size, Color c, {FontWeight w = FontWeight.w500}) =>
      TextPainter(
        text: TextSpan(text: t, style: TextStyle(fontSize: size, color: c, fontWeight: w)),
        textDirection: ui.TextDirection.ltr,
      )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    const left = 36.0, right = 14.0, top = 30.0, bottom = 26.0;
    final w = size.width - left - right;
    final h = size.height - top - bottom;
    final maxV = data.fold<int>(0, (m, e) => math.max(m, e.value));
    // Round the axis top to a tidy number.
    final step = math.max(1, (maxV / 4).ceil());
    final mag = math.pow(10, (math.log(step) / math.ln10).floor()).toInt();
    final tidy = ((step / mag).ceil() * mag);
    final axisMax = tidy * 4;

    final grid = Paint()
      ..color = AppTokens.border
      ..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = top + h - h * i / 4;
      canvas.drawLine(Offset(left, y), Offset(left + w, y), grid);
      final t = _text('${tidy * i}', 11, AppTokens.textMuted);
      t.paint(canvas, Offset(left - t.width - 6, y - t.height / 2));
    }

    final pts = <Offset>[
      for (var i = 0; i < data.length; i++)
        Offset(left + w * i / (data.length - 1), top + h - h * data[i].value / axisMax),
    ];

    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final a = pts[i], b = pts[i + 1];
      final mx = (a.dx + b.dx) / 2;
      line.cubicTo(mx, a.dy, mx, b.dy, b.dx, b.dy);
    }
    final area = Path.from(line)
      ..lineTo(pts.last.dx, top + h)
      ..lineTo(pts.first.dx, top + h)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppTokens.primary.withValues(alpha: 0.28), AppTokens.primary.withValues(alpha: 0.02)],
        ).createShader(Rect.fromLTWH(left, top, w, h)),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = AppTokens.primary,
    );

    for (var i = 0; i < pts.length; i++) {
      final p = pts[i];
      canvas.drawCircle(p, 6, Paint()..color = Colors.white);
      canvas.drawCircle(
          p,
          6,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = AppTokens.primary);
      // value bubble
      final isLast = i == pts.length - 1;
      final t = _text('${data[i].value}', 12, isLast ? Colors.white : AppTokens.primaryDark, w: FontWeight.w700);
      final bw = t.width + 14, bh = t.height + 6;
      var bx = p.dx - bw / 2;
      bx = bx.clamp(0.0, size.width - bw);
      final by = p.dy - bh - 10;
      final rr = RRect.fromRectAndRadius(Rect.fromLTWH(bx, by, bw, bh), const Radius.circular(10));
      canvas.drawRRect(rr, Paint()..color = isLast ? AppTokens.primary : AppTokens.primarySoft);
      t.paint(canvas, Offset(bx + 7, by + 3));
      // x label
      final lt = _text(data[i].key, 11, AppTokens.textMuted);
      var lx = p.dx - lt.width / 2;
      lx = lx.clamp(0.0, size.width - lt.width);
      lt.paint(canvas, Offset(lx, top + h + 8));
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) => old.data != data;
}

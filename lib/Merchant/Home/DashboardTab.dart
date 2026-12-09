import 'dart:math' as math;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../Models/MerchantDashboardModel.dart';
import '../../core/i18n.dart';
import '../../core/shell_nav.dart';
import '../../Network/MerchantNetwork.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';
import '../Dashboard/balance/balance_controller.dart';
import '../Dashboard/balance/balance_details_page.dart';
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
  String _filter = 'monthly';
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
    _refresh();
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
      net.getMerchantDashboardData(
        type: _range == null ? _filter : 'all',
        startDate: _range == null ? '' : DateFormat('yyyy-MM-dd').format(_range!.start),
        endDate: _range == null ? '' : DateFormat('yyyy-MM-dd').format(_range!.end),
      ),
      net.fetchSliderImages(),
    ]);
    if (!mounted) return;
    setState(() {
      _data = results[0] as MerchantDashboardModel?;
      _banners = results[1] as List<String>;
      _failed = _data == null;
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
        _paidAll = num.tryParse(b.merchantPaid ?? '');
      });
    } catch (_) {}
  }

  Future<void> _loadBank() async {
    try {
      final u = await MerchantNetwork().getUserData();
      final bank = (u.nameOfBank ?? '').toString().trim();
      final ac = (u.bankAcNo ?? '').toString().trim();
      if (bank.isEmpty && ac.isEmpty) return;
      final tail = ac.length > 4 ? ac.substring(ac.length - 4) : ac;
      if (mounted) setState(() => _bankLine = 'To $bank ${ac.isEmpty ? '' : '••••$tail'}'.trim());
    } catch (_) {}
  }

  Future<InvoiceSummary?> _loadLastInvoice() async {
    try {
      final page = await InvoiceRepo.instance.page(0);
      if (page.isEmpty) return null;
      return await InvoiceRepo.instance.summary(page.first);
    } catch (_) {
      return null;
    }
  }

  String _money(num? v) => '৳${_num.format(v ?? 0)}';

  @override
  Widget build(BuildContext context) {
    final d = _data;
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppTokens.gap),
        children: [
          if (_banners.isNotEmpty && !_bannerHidden) _bannerCarousel(),
          SectionTitle(I18n.tr('Orders')),
          if (_updated != null)
            Text('Updated ${DateFormat('hh:mm a').format(_updated!)}. Pull down to refresh.',
                style: const TextStyle(color: AppTokens.textMuted, fontSize: 13)),
          const SizedBox(height: 12),
          _filterRow(),
          const SizedBox(height: 12),
          if (_loading && d == null)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
          else if (_failed)
            AppCard(
              child: Column(children: [
                const Text('Could not load the dashboard.', style: TextStyle(color: AppTokens.danger)),
                TextButton(onPressed: _refresh, child: const Text('Retry')),
              ]),
            )
          else if (d != null) ...[
            _pendingActions(d),
            _insightCard(d),
            const SizedBox(height: 12),
            StatTile(
              label: I18n.tr('Upcoming payment'),
              value: _money(_due ?? d.merchantUnpaid),
              caption: _bankLine ?? 'Tap to view details or request payment',
              icon: Icons.account_balance_wallet_outlined,
              onTap: () => Get.to(() => BalanceDetails()),
            ),
            const SizedBox(height: 10),
            StatTile(
              label: I18n.tr('Amount paid'),
              value: _money(_paidAll ?? d.merchantPaid),
              caption: 'Paid out to you so far (all time)',
              icon: Icons.check_circle_outline,
            ),
            const SizedBox(height: 10),
            StatTile(
              label: I18n.tr('In review'),
              value: '${d.inreview ?? 0} parcel(s)',
              caption: 'Waiting for review',
              icon: Icons.info_outline,
            ),
            const SizedBox(height: 10),
            _lastInvoiceCard(),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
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
    return Row(children: [
      Expanded(
        child: DropdownButtonFormField<String>(
          key: ValueKey('f-$_filter-${_range != null}'),
          initialValue: _range == null ? _filter : null,
          isExpanded: true,
          hint: Text(_range == null
              ? 'Period'
              : '${DateFormat('dd MMM').format(_range!.start)} - ${DateFormat('dd MMM').format(_range!.end)}'),
          decoration: const InputDecoration(prefixIcon: Icon(Icons.calendar_today, size: 18)),
          items: _filters.entries
              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
              .toList(),
          onChanged: (v) {
            if (v == null) return;
            _filter = v;
            _range = null;
            _refresh();
          },
        ),
      ),
      const SizedBox(width: 8),
      OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 50)),
        onPressed: () async {
          final r = await showDateRangePicker(
            context: context,
            firstDate: DateTime(2020),
            lastDate: DateTime.now(),
            initialDateRange: _range,
          );
          if (r != null) {
            _range = r;
            _refresh();
          }
        },
        child: const Icon(Icons.date_range),
      ),
    ]);
  }

  Widget _insightCard(MerchantDashboardModel d) {
    final parts = <_Slice>[
      _Slice('Delivered', d.deliveredParcel ?? 0, AppTokens.primary, amount: d.deliveredParcelAmt),
      _Slice('Partial delivery', d.partialDelivered ?? 0, const Color(0xFF7CC4A8)),
      _Slice('Pending', d.pendingParcel ?? 0, AppTokens.info, amount: d.pendingParcelAmt),
      _Slice('In review', d.inreview ?? 0, AppTokens.accent),
      _Slice('On hold', d.totalHold ?? 0, const Color(0xFFFF8A00)),
      _Slice('Rescheduled', d.rescheduled ?? 0, const Color(0xFF8B5CF6)),
      _Slice('Returned', d.returnmerchant ?? 0, const Color(0xFFE8738A)),
      _Slice('Cancelled', d.cancelParcel ?? 0, AppTokens.danger, amount: d.cancelParcelAmt),
    ];
    final total = d.placepercel ?? parts.fold<int>(0, (s, p) => s + p.value);
    return Column(children: [
      AppCard(
        child: SizedBox(
          height: 210,
          child: Stack(alignment: Alignment.center, children: [
            CustomPaint(size: const Size.square(200), painter: _DonutPainter(parts)),
            Column(mainAxisSize: MainAxisSize.min, children: [
              Text(I18n.tr('Total orders'), style: const TextStyle(color: AppTokens.textMuted)),
              Text(_num.format(total), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
              Text(_money(d.totalAmt), style: const TextStyle(color: AppTokens.textMuted)),
            ]),
          ]),
        ),
      ),
      const SizedBox(height: 10),
      // One bordered tile per status, two per row.
      LayoutBuilder(builder: (context, c) {
        final w = (c.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [for (final p in parts) SizedBox(width: w, height: 118, child: _statusTile(p, total))],
        );
      }),
    ]);
  }

  Widget _statusTile(_Slice p, int total) {
    final pct = total == 0 ? 0.0 : p.value / total * 100;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius),
        border: Border.all(color: p.color, width: 1.6),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Row(children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: p.color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(p.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ]),
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Text('${p.value}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: AppTokens.bg, borderRadius: BorderRadius.circular(6)),
            child: Text('${pct.toStringAsFixed(pct == pct.roundToDouble() ? 0 : 1)}%',
                style: const TextStyle(fontSize: 12, color: AppTokens.textMuted)),
          ),
        ]),
        // Always the same three rows, so every tile has the same layout.
        Text(p.amount != null ? _money(p.amount) : ' ', style: const TextStyle(color: AppTokens.textMuted)),
      ]),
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

  Widget _lastInvoiceCard() {
    return FutureBuilder<InvoiceSummary?>(
      future: _lastInvoice,
      builder: (context, snap) {
        final s = snap.data;
        String value = '...';
        String? caption;
        if (snap.connectionState == ConnectionState.done) {
          if (s == null) {
            value = '—';
            caption = 'No invoices yet';
          } else {
            value = _money(s.receivable);
            final dt = DateTime.tryParse(s.payment.createdAt ?? '');
            caption = 'Invoice #${s.payment.id}${dt == null ? '' : '  •  ${DateFormat('dd MMM, yyyy').format(dt)}'}';
          }
        }
        return StatTile(
          label: I18n.tr('Last invoice'),
          value: value,
          caption: caption,
          icon: Icons.receipt_long_outlined,
        );
      },
    );
  }
}

class _Slice {
  final String label;
  final int value;
  final Color color;
  final int? amount;
  _Slice(this.label, this.value, this.color, {this.amount});
}

class _DonutPainter extends CustomPainter {
  final List<_Slice> slices;
  _DonutPainter(this.slices);

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 26.0;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    final total = slices.fold<int>(0, (s, p) => s + p.value);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = AppTokens.border;
    if (total == 0) {
      canvas.drawArc(rect, 0, math.pi * 2, false, base);
      return;
    }
    var start = -math.pi / 2;
    for (final s in slices.where((e) => e.value > 0)) {
      final sweep = s.value / total * math.pi * 2;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = s.color;
      canvas.drawArc(rect, start, math.max(0, sweep - 0.03), false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) => old.slices != slices;
}

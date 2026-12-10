import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
          if ((_store.updated ?? _updated) != null)
            Text('Updated ${DateFormat('hh:mm a').format((_store.updated ?? _updated)!)}. Refreshes automatically.',
                style: const TextStyle(color: AppTokens.textMuted, fontSize: 13)),
          const SizedBox(height: 12),
          _filterRow(),
          const SizedBox(height: 12),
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
            const SizedBox(height: 12),
            StatTile(
              label: I18n.tr('Upcoming payment'),
              value: _money(_due ?? d?.merchantUnpaid),
              caption: _bankLine ?? 'Tap to view details or request payment',
              icon: Icons.account_balance_wallet_outlined,
              onTap: () => Get.to(() => BalanceDetails()),
            ),
            const SizedBox(height: 10),
            StatTile(
              label: I18n.tr('Amount paid'),
              value: _money(_paidAll ?? d?.merchantPaid),
              caption: 'Paid out to you so far (all time)',
              icon: Icons.check_circle_outline,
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
            setState(() {
              _filter = v;
              _range = null;
            });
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
          if (r != null) setState(() => _range = r);
        },
        child: const Icon(Icons.date_range),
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
    final parts = <_Slice>[
      for (var i = 0; i < titles.length; i++)
        _Slice(titles[i], byTitle[titles[i]]!.length, _colorFor(titles[i], i),
            amount: codOf(byTitle[titles[i]]!)),
    ];
    final total = rows.length;
    final totalAmt = codOf(rows);
    return Column(children: [
      _trendCard(rows, total, totalAmt),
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
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTokens.primaryDark, AppTokens.primary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(children: [
            const Icon(Icons.inventory_2_outlined, color: Colors.white, size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(I18n.tr('Total orders'), style: const TextStyle(color: Colors.white70, fontSize: 13)),
                Text(_num.format(total),
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
              ]),
            ),
            Container(width: 1, height: 44, color: Colors.white30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Total parcel value', style: TextStyle(color: Colors.white70, fontSize: 13)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(_money(totalAmt),
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                ),
              ]),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.show_chart, color: AppTokens.primary),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Orders trend', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              ),
              const StatusChip('Total orders', tone: ChipTone.success),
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

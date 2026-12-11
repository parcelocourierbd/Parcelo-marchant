import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../Models/ParcelModel.dart';
import '../../core/parcel_store.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';
import '../Deliveries/delivery_status.dart';

/// Reports built only from the parcels already loaded (ParcelStore):
///   Areas   - parcels, delivered and returned per delivery area, success rate
///   Returns - returned / cancelled parcels, how much money they are worth
/// No new API is needed.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _store = ParcelStore.instance;
  final _fmt = NumberFormat.decimalPattern();
  int _days = 0; // 0 = all time

  @override
  void initState() {
    super.initState();
    _store.addListener(_on);
    _store.loadAll();
  }

  void _on() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _store.removeListener(_on);
    super.dispose();
  }

  List<Parcels> get _rows {
    if (_days == 0) return _store.items;
    final from = DateTime.now().subtract(Duration(days: _days));
    return _store.items.where((p) {
      final d = DateTime.tryParse(p.createdAt ?? '');
      return d != null && d.isAfter(from);
    }).toList();
  }

  DeliveryGroup _g(Parcels p) => DeliveryStatus.groupOf(StatusNames.title(p.status));

  /// What the parcel is worth: its COD, or - once cancelled and zeroed - the
  /// COD the app saw before.
  num _value(Parcels p) {
    final cod = num.tryParse(p.cod ?? '') ?? 0;
    return cod > 0 ? cod : _store.codBeforeCancel(p.trackingCode, p.cod);
  }

  String _area(Parcels p) {
    final d = (p.district?.name ?? '').trim();
    if (d.isNotEmpty) return d;
    final a = (p.deliveryArea ?? '').toString().trim();
    return a.isEmpty ? 'Unknown area' : a;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppTokens.bg,
        appBar: AppBar(
          backgroundColor: AppTokens.primary,
          foregroundColor: Colors.white,
          title: const Text('Reports', style: TextStyle(fontWeight: FontWeight.w700)),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [Tab(text: 'Areas'), Tab(text: 'Returns')],
          ),
        ),
        body: Column(children: [
          _period(),
          Expanded(
            child: _store.items.isEmpty
                ? (_store.loading
                    ? const Center(child: CircularProgressIndicator())
                    : const EmptyState(icon: Icons.insights_outlined, message: 'No parcels yet'))
                : TabBarView(children: [_areas(), _returns()]),
          ),
        ]),
      ),
    );
  }

  Widget _period() {
    Widget chip(String l, int d) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(l),
            selected: _days == d,
            showCheckmark: false,
            onSelected: (_) => setState(() => _days = d),
            selectedColor: AppTokens.primary,
            backgroundColor: AppTokens.surface,
            side: BorderSide(color: _days == d ? AppTokens.primary : AppTokens.border),
            labelStyle: TextStyle(
                color: _days == d ? Colors.white : AppTokens.text, fontWeight: FontWeight.w600, fontSize: 13),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppTokens.gap, 10, AppTokens.gap, 4),
      child: SizedBox(
        height: 40,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          chip('All time', 0),
          chip('Last 7 days', 7),
          chip('Last 30 days', 30),
          chip('Last 90 days', 90),
        ]),
      ),
    );
  }

  // ------------------------------------------------------------------ areas
  Widget _areas() {
    final rows = _rows;
    final byArea = <String, List<Parcels>>{};
    for (final p in rows) {
      byArea.putIfAbsent(_area(p), () => []).add(p);
    }
    int count(List<Parcels> l, bool Function(DeliveryGroup) f) => l.where((p) => f(_g(p))).length;
    bool bad(DeliveryGroup g) =>
        g == DeliveryGroup.returned || g == DeliveryGroup.cancelled;
    bool ok(DeliveryGroup g) => g == DeliveryGroup.completed;

    final done = count(rows, ok);
    final lost = count(rows, bad);
    final finished = done + lost;
    final rate = finished == 0 ? 0.0 : done / finished * 100;

    final entries = byArea.entries.toList()..sort((a, b) => b.value.length.compareTo(a.value.length));
    return ListView(padding: const EdgeInsets.all(AppTokens.gap), children: [
      AppCard(
        child: Row(children: [
          _big('${rate.toStringAsFixed(rate == rate.roundToDouble() ? 0 : 1)}%', 'Success rate',
              AppTokens.primary),
          _big('$done', 'Delivered', AppTokens.primary),
          _big('$lost', 'Returned / cancelled', AppTokens.danger),
        ]),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(4, 14, 4, 6),
        child: Text('Success rate counts only finished parcels (delivered vs returned or cancelled).',
            style: TextStyle(color: AppTokens.textMuted, fontSize: 12.5)),
      ),
      for (final e in entries) _areaCard(e.key, e.value, count),
    ]);
  }

  Widget _big(String v, String l, Color c) => Expanded(
        child: Column(children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(v, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: c)),
          ),
          const SizedBox(height: 2),
          Text(l,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTokens.textMuted, fontSize: 12)),
        ]),
      );

  Widget _areaCard(String name, List<Parcels> l, int Function(List<Parcels>, bool Function(DeliveryGroup)) count) {
    final done = count(l, (g) => g == DeliveryGroup.completed);
    final lost = count(l, (g) => g == DeliveryGroup.returned || g == DeliveryGroup.cancelled);
    final rest = l.length - done - lost;
    final finished = done + lost;
    final rate = finished == 0 ? null : done / finished * 100;
    final risky = finished >= 5 && lost / finished >= 0.3;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            ),
            if (risky) const StatusChip('High returns', tone: ChipTone.danger),
            const SizedBox(width: 8),
            Text(rate == null ? '—' : '${rate.toStringAsFixed(0)}%',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: rate == null
                        ? AppTokens.textMuted
                        : (rate >= 80 ? AppTokens.primary : (rate >= 60 ? AppTokens.accent : AppTokens.danger)))),
          ]),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 10,
              child: Row(children: [
                if (done > 0) Expanded(flex: done, child: Container(color: AppTokens.primary)),
                if (rest > 0) Expanded(flex: rest, child: Container(color: AppTokens.border)),
                if (lost > 0) Expanded(flex: lost, child: Container(color: AppTokens.danger)),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          Text('${l.length} parcels  •  $done delivered  •  $lost returned/cancelled  •  $rest on the way',
              style: const TextStyle(color: AppTokens.textMuted, fontSize: 12.5)),
        ]),
      ),
    );
  }

  // ---------------------------------------------------------------- returns
  Widget _returns() {
    final rows = _rows;
    final ret = rows.where((p) => _g(p) == DeliveryGroup.returned).toList();
    final can = rows.where((p) => _g(p) == DeliveryGroup.cancelled).toList();
    num sum(List<Parcels> l) => l.fold<num>(0, (s, p) => s + _value(p));
    final finished = rows.where((p) {
      final g = _g(p);
      return g == DeliveryGroup.completed || g == DeliveryGroup.returned || g == DeliveryGroup.cancelled;
    }).length;
    final lostN = ret.length + can.length;
    final lostRate = finished == 0 ? 0.0 : lostN / finished * 100;

    final byArea = <String, int>{};
    for (final p in [...ret, ...can]) {
      byArea[_area(p)] = (byArea[_area(p)] ?? 0) + 1;
    }
    final top = byArea.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final recent = [...ret, ...can]
      ..sort((a, b) => (b.updatedAt ?? '').compareTo(a.updatedAt ?? ''));

    return ListView(padding: const EdgeInsets.all(AppTokens.gap), children: [
      Row(children: [
        Expanded(child: _tile('Returned', '${ret.length}', '৳${_fmt.format(sum(ret))}', AppTokens.danger)),
        const SizedBox(width: 10),
        Expanded(child: _tile('Cancelled', '${can.length}', '৳${_fmt.format(sum(can))}', AppTokens.accent)),
      ]),
      const SizedBox(height: 10),
      AppCard(
        child: Row(children: [
          const Icon(Icons.trending_down_rounded, color: AppTokens.danger),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
                'Return + cancel rate: ${lostRate.toStringAsFixed(lostRate == lostRate.roundToDouble() ? 0 : 1)}% '
                'of finished parcels',
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(4, 12, 4, 4),
        child: Text('Amounts are the COD the parcels were worth. For cancelled parcels this is the amount the app saw '
            'before the server set it to 0, so very old cancellations may show ৳0.',
            style: TextStyle(color: AppTokens.textMuted, fontSize: 12.5)),
      ),
      if (top.isNotEmpty) ...[
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 12, 4, 8),
          child: Text('Where parcels come back from', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        ),
        AppCard(
          child: Column(children: [
            for (final e in top.take(6))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  Expanded(child: Text(e.key)),
                  Text('${e.value}', style: const TextStyle(fontWeight: FontWeight.w800)),
                ]),
              ),
          ]),
        ),
      ],
      if (recent.isNotEmpty) ...[
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 16, 4, 8),
          child: Text('Latest returned & cancelled', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        ),
        for (final p in recent.take(25)) _retRow(p),
      ],
    ]);
  }

  Widget _tile(String t, String n, String amt, Color c) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t, style: const TextStyle(color: AppTokens.textMuted, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(n, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: c)),
          Text(amt, style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
      );

  Widget _retRow(Parcels p) {
    final v = _value(p);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        padding: const EdgeInsets.all(12),
        onTap: () => Get.toNamed('/merchant/parcel/details/${p.trackingCode}'),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.recipientName ?? '', style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('${p.trackingCode ?? ''}  •  ${StatusNames.title(p.status)}',
                  style: const TextStyle(color: AppTokens.textMuted, fontSize: 12.5)),
            ]),
          ),
          Text(v > 0 ? '৳${_fmt.format(v)}' : '—', style: const TextStyle(fontWeight: FontWeight.w800)),
        ]),
      ),
    );
  }
}

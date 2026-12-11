import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../Models/ParcelModel.dart';
import '../../core/parcel_store.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';
import '../Deliveries/delivery_status.dart';

/// Month calendar of delivered parcels and the money they bring you.
/// Built only from parcels already loaded:
///   day      = the day the parcel was delivered (its last update)
///   amount   = what you receive: server merchantAmount, else COD - charges
///   green    = paid out to you, amber = still to be paid
/// It shows what is owed to you and since when. The actual payout date is
/// decided by Parcelo's invoices, so it is not guessed here.
class PaymentCalendarScreen extends StatefulWidget {
  const PaymentCalendarScreen({super.key});

  @override
  State<PaymentCalendarScreen> createState() => _PaymentCalendarScreenState();
}

class _Day {
  final paid = <Parcels>[];
  final due = <Parcels>[];
  num paidAmt = 0;
  num dueAmt = 0;
}

class _PaymentCalendarScreenState extends State<PaymentCalendarScreen> {
  final _store = ParcelStore.instance;
  final _fmt = NumberFormat.decimalPattern();
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  Map<String, _Day> _days = {};
  num _allDue = 0;
  DateTime? _oldestDue;

  @override
  void initState() {
    super.initState();
    _store.addListener(_rebuild);
    _store.loadAll();
    _compute();
  }

  @override
  void dispose() {
    _store.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (!mounted) return;
    setState(_compute);
  }

  static String _key(DateTime d) => '${d.year}-${d.month}-${d.day}';

  num _net(Parcels p) {
    final server = num.tryParse(p.merchantAmount ?? '');
    if (server != null && server > 0) return server;
    final cod = num.tryParse(p.cod ?? '') ?? 0;
    final del = num.tryParse(p.deliveryCharge ?? '') ?? 0;
    final cc = num.tryParse(p.codCharge ?? '') ?? 0;
    return cod - del - cc;
  }

  void _compute() {
    final m = <String, _Day>{};
    num due = 0;
    DateTime? oldest;
    for (final p in _store.items) {
      if (DeliveryStatus.groupOf(StatusNames.title(p.status)) != DeliveryGroup.completed) continue;
      final d = DateTime.tryParse(p.updatedAt ?? p.createdAt ?? '');
      if (d == null) continue;
      final day = m.putIfAbsent(_key(d), () => _Day());
      final amt = _net(p);
      if (p.merchantpayStatus?.toString() == '1') {
        day.paid.add(p);
        day.paidAmt += amt;
      } else {
        day.due.add(p);
        day.dueAmt += amt;
        due += amt;
        if (oldest == null || d.isBefore(oldest)) oldest = d;
      }
    }
    _days = m;
    _allDue = due;
    _oldestDue = oldest;
  }

  String _short(num v) {
    final a = v.abs();
    if (a >= 100000) return '${(v / 100000).toStringAsFixed(1)}L';
    if (a >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.round().toString();
  }

  @override
  Widget build(BuildContext context) {
    final first = DateTime(_month.year, _month.month, 1);
    final daysIn = DateTime(_month.year, _month.month + 1, 0).day;
    final lead = first.weekday % 7; // Sunday first
    num mPaid = 0, mDue = 0;
    for (var d = 1; d <= daysIn; d++) {
      final x = _days[_key(DateTime(_month.year, _month.month, d))];
      if (x != null) {
        mPaid += x.paidAmt;
        mDue += x.dueAmt;
      }
    }
    final isNow = _month.year == DateTime.now().year && _month.month == DateTime.now().month;
    return Scaffold(
      backgroundColor: AppTokens.bg,
      appBar: AppBar(
        backgroundColor: AppTokens.primary,
        foregroundColor: Colors.white,
        title: const Text('Payment calendar', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(padding: const EdgeInsets.all(AppTokens.gap), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
                colors: [AppTokens.primaryDark, AppTokens.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Waiting to be paid to you', style: TextStyle(color: Colors.white70)),
            Text('৳${_fmt.format(_allDue.round())}',
                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
            if (_oldestDue != null)
              Text('Oldest delivery in this amount: ${DateFormat('dd MMM yyyy').format(_oldestDue!)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          IconButton(
            onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Center(
              child: Text(DateFormat('MMMM yyyy').format(_month),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            ),
          ),
          IconButton(
            onPressed: isNow ? null : () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
            icon: const Icon(Icons.chevron_right),
          ),
        ]),
        Row(children: [
          Expanded(child: _tot('Paid this month', mPaid, AppTokens.primary)),
          const SizedBox(width: 10),
          Expanded(child: _tot('Still to be paid', mDue, AppTokens.accent)),
        ]),
        const SizedBox(height: 10),
        AppCard(
          padding: const EdgeInsets.all(10),
          child: Column(children: [
            Row(children: [
              for (final d in const ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
                Expanded(
                  child: Center(
                    child: Text(d, style: const TextStyle(color: AppTokens.textMuted, fontWeight: FontWeight.w700)),
                  ),
                ),
            ]),
            const SizedBox(height: 6),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 0.78,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              children: [
                for (var i = 0; i < lead; i++) const SizedBox.shrink(),
                for (var d = 1; d <= daysIn; d++) _cell(DateTime(_month.year, _month.month, d)),
              ],
            ),
            const SizedBox(height: 8),
            const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              _Dot(AppTokens.primary),
              SizedBox(width: 4),
              Text('Paid', style: TextStyle(fontSize: 12)),
              SizedBox(width: 14),
              _Dot(AppTokens.accent),
              SizedBox(width: 4),
              Text('To be paid', style: TextStyle(fontSize: 12)),
            ]),
          ]),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 12, 4, 0),
          child: Text(
              'Each day shows what you receive for parcels delivered that day (COD minus charges). '
              'The payout date itself is set by Parcelo when the invoice is made.',
              style: TextStyle(color: AppTokens.textMuted, fontSize: 12.5)),
        ),
      ]),
    );
  }

  Widget _tot(String l, num v, Color c) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l, style: const TextStyle(color: AppTokens.textMuted, fontSize: 12.5)),
          const SizedBox(height: 2),
          Text('৳${_fmt.format(v.round())}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: c)),
        ]),
      );

  Widget _cell(DateTime d) {
    final x = _days[_key(d)];
    final today = _key(d) == _key(DateTime.now());
    Color? bg;
    String? label;
    if (x != null) {
      if (x.dueAmt != 0) {
        bg = AppTokens.accent;
        label = _short(x.dueAmt);
      } else {
        bg = AppTokens.primary;
        label = _short(x.paidAmt);
      }
    }
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: x == null ? null : () => _open(d, x),
      child: Container(
        decoration: BoxDecoration(
          color: bg?.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: today ? AppTokens.primary : Colors.transparent, width: 1.5),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('${d.day}', style: TextStyle(fontWeight: FontWeight.w700, color: x == null ? AppTokens.textMuted : AppTokens.text)),
          if (label != null)
            FittedBox(
              child: Text(label, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: bg)),
            ),
        ]),
      ),
    );
  }

  void _open(DateTime d, _Day x) {
    Widget row(Parcels p, bool paid) => ListTile(
          dense: true,
          title: Text(p.recipientName ?? ''),
          subtitle: Text(p.trackingCode ?? ''),
          trailing: Text('৳${_fmt.format(_net(p).round())}',
              style: TextStyle(fontWeight: FontWeight.w800, color: paid ? AppTokens.primary : AppTokens.accent)),
          onTap: () {
            Navigator.pop(context);
            Get.toNamed('/merchant/parcel/details/${p.trackingCode}');
          },
        );
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        builder: (_, ctl) => ListView(controller: ctl, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(DateFormat('EEEE, dd MMM yyyy').format(d),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ),
          if (x.due.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text('To be paid  ৳${_fmt.format(x.dueAmt.round())}',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppTokens.accent)),
            ),
            for (final p in x.due) row(p, false),
          ],
          if (x.paid.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text('Paid  ৳${_fmt.format(x.paidAmt.round())}',
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppTokens.primary)),
            ),
            for (final p in x.paid) row(p, true),
          ],
        ]),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final Color c;
  const _Dot(this.c);
  @override
  Widget build(BuildContext context) =>
      Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle));
}

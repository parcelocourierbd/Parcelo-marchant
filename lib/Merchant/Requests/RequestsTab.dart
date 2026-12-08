import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';
import '../../core/i18n.dart';
import 'requests_repo.dart';

class RequestsTab extends StatefulWidget {
  const RequestsTab({super.key});

  @override
  State<RequestsTab> createState() => _RequestsTabState();
}

class _RequestsTabState extends State<RequestsTab> {
  final _repo = RequestsRepo.instance;
  int _seg = 0;
  List<ReturnRequest> _returns = [];
  List<ScheduledDelivery> _scheduled = [];
  bool _loading = true;
  final _search = TextEditingController();
  String _q = '';
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _load();
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final r = await _repo.returns();
    final s = await _repo.scheduled();
    if (!mounted) return;
    setState(() {
      _returns = r;
      _scheduled = s;
      _loading = false;
    });
  }

  String _left(DateTime t) {
    final d = t.difference(DateTime.now());
    if (d.isNegative) return 'Expired';
    return 'Expires in ${d.inHours} h ${d.inMinutes % 60} min';
  }

  Future<bool> _confirm(String title, String body) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Confirm')),
        ],
      ),
    );
    return ok == true;
  }

  Future<DateTime?> _pickDate() => showDatePicker(
        context: context,
        initialDate: DateTime.now().add(const Duration(days: 1)),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 14)),
      );

  void _toast(String m) => Get.snackbar('Done', m, snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 2));

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppTokens.gap),
        children: [
          if (_repo.isDemo) const DemoDataBanner(),
          if (_repo.isDemo) const SizedBox(height: 12),
          SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 0, label: Text('${I18n.tr('Return')} (${_returns.length})')),
              ButtonSegment(value: 1, label: Text('${I18n.tr('Scheduled')} (${_scheduled.length})')),
            ],
            selected: {_seg},
            onSelectionChanged: (s) => setState(() => _seg = s.first),
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
          else if (_seg == 0)
            ..._returnList()
          else
            ..._scheduledList(),
        ],
      ),
    );
  }

  List<Widget> _returnList() {
    final items = _returns.where((r) {
      if (_q.isEmpty) return true;
      return '${r.consignmentId} ${r.phone}'.toLowerCase().contains(_q.toLowerCase());
    }).toList();
    return [
      AppCard(
        child: const Text(
          'These parcels were marked "Returned" by the delivery agent. Choose an action before the time runs out; otherwise they proceed to return automatically.',
          style: TextStyle(color: AppTokens.textMuted),
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _search,
        onChanged: (v) => setState(() => _q = v.trim()),
        decoration: const InputDecoration(hintText: 'Consignment ID or phone', prefixIcon: Icon(Icons.search)),
      ),
      const SizedBox(height: 12),
      if (items.isEmpty) const EmptyState(icon: Icons.assignment_turned_in_outlined, message: 'No return requests'),
      for (final r in items) ...[
        _returnCard(r),
        const SizedBox(height: 10),
      ],
    ];
  }

  Widget _returnCard(ReturnRequest r) {
    final expired = r.expiresAt.isBefore(DateTime.now());
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Row(children: [
              Flexible(child: Text('#${r.consignmentId}', style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.copy, size: 16),
                onPressed: () => Clipboard.setData(ClipboardData(text: r.consignmentId)),
              ),
            ]),
          ),
          StatusChip(_left(r.expiresAt), tone: expired ? ChipTone.danger : ChipTone.warning),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(child: Text(r.recipient, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
          Text('৳${r.amount}', style: const TextStyle(fontWeight: FontWeight.w800)),
        ]),
        Text(r.phone, style: const TextStyle(color: AppTokens.textMuted)),
        Text(r.address, style: const TextStyle(color: AppTokens.textMuted), maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 42), foregroundColor: AppTokens.textMuted, side: const BorderSide(color: AppTokens.border)),
              onPressed: expired ? null : () async {
                if (await _confirm('Reprocess', 'Send this parcel for delivery again?')) {
                  await _repo.reprocess(r.id);
                  _toast('Sent for reprocessing');
                  _load();
                }
              },
              child: Text(I18n.tr('Reprocess')),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 42)),
              onPressed: expired ? null : () async {
                final d = await _pickDate();
                if (d == null) return;
                await _repo.reattempt(r.id, d);
                _toast('Reattempt on ${DateFormat('dd MMM').format(d)}');
                _load();
              },
              child: Text(I18n.tr('Reattempt')),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 42), padding: EdgeInsets.zero),
              onPressed: expired ? null : () async {
                if (await _confirm('Accept return', 'The parcel will be returned to you.')) {
                  await _repo.acceptReturn(r.id);
                  _toast('Return accepted');
                  _load();
                }
              },
              child: Text(I18n.tr('Accept return')),
            ),
          ),
        ]),
      ]),
    );
  }

  List<Widget> _scheduledList() {
    if (_scheduled.isEmpty) {
      return [const EmptyState(icon: Icons.event_available_outlined, message: 'No scheduled deliveries')];
    }
    return [
      for (final s in _scheduled) ...[
        AppCard(
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('#${s.consignmentId}', style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('${s.recipient}  •  ${s.phone}', style: const TextStyle(color: AppTokens.textMuted)),
                const SizedBox(height: 6),
                StatusChip(DateFormat('EEE, dd MMM').format(s.date), tone: ChipTone.info),
              ]),
            ),
            TextButton(
              onPressed: () async {
                final d = await _pickDate();
                if (d == null) return;
                await _repo.reschedule(s.id, d);
                _load();
              },
              child: const Text('Change date'),
            ),
          ]),
        ),
        const SizedBox(height: 10),
      ],
    ];
  }
}

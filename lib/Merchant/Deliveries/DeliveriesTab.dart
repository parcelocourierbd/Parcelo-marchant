import '../../core/export_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Models/ParcelModel.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';
import '../../core/i18n.dart';
import '../../core/parcel_store.dart';
import 'delivery_status.dart';

/// Deliveries tab body (no Scaffold: it lives inside MerchantShell).
/// Uses only the existing GET api/merchant/parcels/{offset} endpoint;
/// tabs, search and filters run on the client over loaded pages.
class DeliveriesTab extends StatefulWidget {
  const DeliveriesTab({super.key});

  @override
  State<DeliveriesTab> createState() => _DeliveriesTabState();
}

enum _Paid { any, paid, unpaid }

class _DeliveriesTabState extends State<DeliveriesTab> {
  final _searchCtl = TextEditingController();
  final _store = ParcelStore.instance;

  List<Parcels> get _all => _store.items;
  bool get _loading => _store.loading;
  String? get _error => _store.error;

  // 0 All, 1 Active, 2 Delivered, 3 Risky, 4 No entry, 5 Returned/Cancelled
  int _tab = 0;
  String _query = '';
  _Paid _paid = _Paid.any;
  DateTimeRange? _range;
  String? _status; // exact status title, null = any
  String _dp = 'all'; // date quick filter: all, today, 7, 30, custom
  bool _showSummary = false;

  static const _tabNames = [
    'All',
    'Active',
    'Delivered',
    'Risky',
    'No entry',
    'Returned / Cancelled'
  ];

  void _onStore() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStore);
    _store.loadAll();
  }

  @override
  void dispose() {
    _store.removeListener(_onStore);
    _searchCtl.dispose();
    super.dispose();
  }

  Future<void> _reload() => _store.loadAll(force: true);

  // ---- helpers -----------------------------------------------------------
  String _statusTitle(Parcels p) => StatusNames.title(p.status);

  DeliveryGroup _group(Parcels p) => DeliveryStatus.groupOf(_statusTitle(p));

  num _money(String? v) => num.tryParse(v ?? '') ?? 0;

  bool _matchesTab(Parcels p) {
    final g = _group(p);
    switch (_tab) {
      case 1:
        return g == DeliveryGroup.active;
      case 2:
        return g == DeliveryGroup.completed;
      case 3:
        return g == DeliveryGroup.risky;
      case 4:
        return g == DeliveryGroup.noEntry;
      case 5:
        return g == DeliveryGroup.returned || g == DeliveryGroup.cancelled;
      default:
        return true;
    }
  }

  bool _matchesFilters(Parcels p) {
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      final hay =
          '${p.recipientName} ${p.recipientPhone} ${p.trackingCode} ${p.recipientAddress}'.toLowerCase();
      if (!hay.contains(q)) return false;
    }
    if (_status != null && _statusTitle(p) != _status) return false;
    final paidStatus = p.merchantpayStatus?.toString();
    if (_paid == _Paid.paid && paidStatus != '1') return false;
    if (_paid == _Paid.unpaid && paidStatus != '2') return false;
    if (_range != null) {
      final d = DateTime.tryParse(p.createdAt ?? '');
      if (d == null) return false;
      final start = DateTime(_range!.start.year, _range!.start.month, _range!.start.day);
      final end = DateTime(_range!.end.year, _range!.end.month, _range!.end.day, 23, 59, 59);
      if (d.isBefore(start) || d.isAfter(end)) return false;
    }
    return true;
  }

  List<Parcels> get _visible =>
      _all.where((p) => _matchesTab(p) && _matchesFilters(p)).toList();

  int get _activeFilterCount =>
      (_paid != _Paid.any ? 1 : 0) + (_range != null ? 1 : 0) + (_status != null ? 1 : 0);

  // ---- UI ----------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final items = _visible;
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppTokens.gap),
        children: [
          Row(children: [
            Expanded(child: SectionTitle(I18n.tr('Deliveries'))),
            TextButton.icon(
              onPressed: items.isEmpty ? null : () => _export(items),
              icon: const Icon(Icons.ios_share, size: 18),
              label: const Text('Export'),
            ),
          ]),
          const SizedBox(height: 8),
          _tabChips(),
          const SizedBox(height: 12),
          _noEntryBanner(),
          _searchRow(),
          const SizedBox(height: 8),
          _dateChips(),
          const SizedBox(height: 8),
          _summaryBlock(items),
          const SizedBox(height: 8),
          if (_error != null)
            AppCard(
                child: Text(_error!,
                    style: const TextStyle(color: AppTokens.danger))),
          if (items.isEmpty && !_loading && _error == null)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: EmptyState(
                  icon: Icons.inbox_outlined, message: 'No deliveries found'),
            ),
          for (final p in items) ...[
            _card(p),
            const SizedBox(height: 10),
          ],
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  /// Date-wise filter, always visible: Any / Today / 7 days / 30 days / pick dates.
  Widget _dateChips() {
    void preset(String key, int days) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      setState(() {
        _dp = key;
        _range = DateTimeRange(start: today.subtract(Duration(days: days)), end: today);
      });
    }

    Widget chip(String label, bool on, VoidCallback tap, {IconData? icon}) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            avatar: icon == null ? null : Icon(icon, size: 16, color: on ? Colors.white : AppTokens.textMuted),
            label: Text(label),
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
    final f = DateFormat('dd MMM');
    return SizedBox(
      height: 40,
      child: ListView(scrollDirection: Axis.horizontal, children: [
        chip('Any date', _dp == 'all', () => setState(() {
              _dp = 'all';
              _range = null;
            })),
        chip('Today', _dp == 'today', () => preset('today', 0)),
        chip('Last 7 days', _dp == '7', () => preset('7', 6)),
        chip('Last 30 days', _dp == '30', () => preset('30', 29)),
        chip(
          _dp == 'custom' && _range != null ? '${f.format(_range!.start)} - ${f.format(_range!.end)}' : 'Pick dates',
          _dp == 'custom',
          () async {
            final r = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
              initialDateRange: _range,
            );
            if (r != null) {
              setState(() {
                _dp = 'custom';
                _range = r;
              });
            }
          },
          icon: Icons.date_range,
        ),
      ]),
    );
  }

  Widget _tabChips() {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _tabNames.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => ChoiceChip(
          label: Text(I18n.tr(_tabNames[i])),
          selected: _tab == i,
          selectedColor: AppTokens.primarySoft,
          onSelected: (_) => setState(() => _tab = i),
        ),
      ),
    );
  }

  Widget _noEntryBanner() {
    final n = _all.where((p) => _group(p) == DeliveryGroup.noEntry).length;
    if (n == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: () => setState(() => _tab = 4),
        child: Row(children: [
          const Icon(Icons.report_gmailerrorred, color: AppTokens.accent),
          const SizedBox(width: 10),
          Expanded(child: Text('$n no-entry parcel(s). Review and take action.')),
          const Icon(Icons.chevron_right, color: AppTokens.textMuted),
        ]),
      ),
    );
  }

  Widget _searchRow() {
    return Row(children: [
      Expanded(
        child: TextField(
          controller: _searchCtl,
          onChanged: (v) => setState(() => _query = v.trim()),
          decoration: InputDecoration(
            hintText: 'Name, phone, address or code',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _searchCtl.clear();
                      setState(() => _query = '');
                    },
                  ),
          ),
        ),
      ),
      const SizedBox(width: 8),
      OutlinedButton.icon(
        onPressed: _openFilters,
        icon: const Icon(Icons.tune, size: 18),
        label: Text(_activeFilterCount == 0 ? I18n.tr('Filters') : '${I18n.tr('Filters')} ($_activeFilterCount)'),
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 50)),
      ),
    ]);
  }

  Widget _summaryBlock(List<Parcels> items) {
    final cod = items.fold<num>(0, (s, p) => s + _money(p.cod));
    final charge = items.fold<num>(0, (s, p) => s + _money(p.deliveryCharge));
    final fmt = NumberFormat.decimalPattern();
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(children: [
        InkWell(
          onTap: () => setState(() => _showSummary = !_showSummary),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              Expanded(
                  child: Text(I18n.tr('Summary'),
                      style: const TextStyle(fontWeight: FontWeight.w700))),
              Text('${items.length} order(s)',
                  style: const TextStyle(color: AppTokens.textMuted)),
              Icon(_showSummary ? Icons.expand_less : Icons.expand_more),
            ]),
          ),
        ),
        if (_showSummary) ...[
          _sumRow('Total COD', '৳${fmt.format(cod)}'),
          _sumRow('Delivery charge', '৳${fmt.format(charge)}'),
          Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 4),
            child: Text(
              'Based on ${_all.length} orders${_loading ? ' (loading…)' : ''}.',
              style: const TextStyle(fontSize: 12, color: AppTokens.textMuted),
            ),
          ),
        ],
      ]),
    );
  }

  Widget _sumRow(String l, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(l, style: const TextStyle(color: AppTokens.textMuted))),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      );

  Widget _card(Parcels p) {
    final g = _group(p);
    final paidStatus = p.merchantpayStatus?.toString();
    final code = p.trackingCode ?? '';
    return AppCard(
      onTap: () => Get.toNamed('/merchant/parcel/details/$code'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          StatusChip(_statusTitle(p), tone: DeliveryStatus.toneOf(g)),
          const SizedBox(width: 6),
          if (paidStatus == '1') const StatusChip('Paid', tone: ChipTone.success),
          if (paidStatus == '2') const StatusChip('Unpaid', tone: ChipTone.warning),
          const Spacer(),
          const Text('View', style: TextStyle(color: AppTokens.primary, fontWeight: FontWeight.w600)),
          const Icon(Icons.chevron_right, size: 18, color: AppTokens.primary),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: Text(p.recipientName ?? '',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          InkWell(
            onTap: () => _call(p.recipientPhone),
            child: Row(children: [
              const Icon(Icons.call, size: 16, color: AppTokens.primary),
              const SizedBox(width: 4),
              Text(p.recipientPhone ?? ''),
            ]),
          ),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: Row(children: [
              Flexible(
                child: Text(code,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppTokens.textMuted)),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.copy, size: 16),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: code));
                  Get.snackbar('Copied', code,
                      snackPosition: SnackPosition.BOTTOM,
                      duration: const Duration(seconds: 1));
                },
              ),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('COD ৳${p.cod ?? 0}', style: const TextStyle(fontWeight: FontWeight.w800)),
            Builder(builder: (_) {
              final was = _store.codBeforeCancel(p.trackingCode, p.cod);
              if (was <= 0) return const SizedBox.shrink();
              return Text('Was ৳${NumberFormat.decimalPattern().format(was)}',
                  style: const TextStyle(color: AppTokens.danger, fontSize: 12.5, fontWeight: FontWeight.w600));
            }),
          ]),
        ]),
      ]),
    );
  }

  /// CSV or PDF of exactly what is on screen (current tab, search, filters).
  Future<void> _export(List<Parcels> items) async {
    final kind = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text('Export ${items.length} parcel(s)',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
          ListTile(
            leading: const Icon(Icons.table_chart_outlined),
            title: const Text('Excel / CSV'),
            subtitle: const Text('Opens in Excel and Google Sheets'),
            onTap: () => Navigator.pop(c, 'csv'),
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined),
            title: const Text('PDF'),
            onTap: () => Navigator.pop(c, 'pdf'),
          ),
        ]),
      ),
    );
    if (kind == null) return;
    final fmt = DateFormat('dd MMM yyyy');
    String date(Parcels p) {
      final d = DateTime.tryParse(p.createdAt ?? '');
      return d == null ? '' : fmt.format(d);
    }

    const header = ['Tracking code', 'Date', 'Recipient', 'Phone', 'Address', 'Status', 'COD', 'Delivery charge'];
    final rows = [
      for (final p in items)
        [
          p.trackingCode,
          date(p),
          p.recipientName,
          p.recipientPhone,
          p.recipientAddress,
          _statusTitle(p),
          p.cod ?? 0,
          p.deliveryCharge ?? 0,
        ]
    ];
    final name = 'parcels_${DateFormat('yyyyMMdd').format(DateTime.now())}';
    try {
      if (kind == 'csv') {
        await ExportUtil.shareCsv(name, header, rows);
      } else {
        final cod = items.fold<num>(0, (s, p) => s + _money(p.cod));
        await ExportUtil.sharePdf(name, 'Parcelo Courier - parcels', header, rows,
            footer: ['Total: ${items.length} parcel(s)   COD: ৳${NumberFormat.decimalPattern().format(cod)}']);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not export.')));
      }
    }
  }

  Future<void> _call(String? phone) async {
    if (phone == null || phone.isEmpty) return;
    await launchUrl(Uri(scheme: 'tel', path: phone));
  }

  Future<void> _openFilters() async {
    var paid = _paid;
    var range = _range;
    var status = _status;
    final titles = _all.map(_statusTitle).toSet().toList()..sort();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Filters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            const Text('Payment'),
            Wrap(spacing: 8, children: [
              for (final e in {
                _Paid.any: 'Any',
                _Paid.paid: 'Paid',
                _Paid.unpaid: 'Unpaid'
              }.entries)
                ChoiceChip(
                  label: Text(e.value),
                  selected: paid == e.key,
                  onSelected: (_) => setSheet(() => paid = e.key),
                ),
            ]),
            const SizedBox(height: 12),
            const Text('Status'),
            Wrap(spacing: 8, children: [
              ChoiceChip(
                label: const Text('Any'),
                selected: status == null,
                onSelected: (_) => setSheet(() => status = null),
              ),
              for (final t in titles)
                ChoiceChip(
                  label: Text(t),
                  selected: status == t,
                  onSelected: (_) => setSheet(() => status = t),
                ),
            ]),
            const SizedBox(height: 12),
            const Text('Created between'),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              icon: const Icon(Icons.date_range),
              label: Text(range == null
                  ? 'Any date'
                  : '${DateFormat('dd MMM').format(range!.start)} - ${DateFormat('dd MMM yyyy').format(range!.end)}'),
              onPressed: () async {
                final r = await showDateRangePicker(
                  context: ctx,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                  initialDateRange: range,
                );
                if (r != null) setSheet(() => range = r);
              },
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setSheet(() {
                    paid = _Paid.any;
                    range = null;
                    status = null;
                  }),
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _paid = paid;
                      _range = range;
                      _dp = range == null ? 'all' : 'custom';
                      _status = status;
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text('Apply'),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

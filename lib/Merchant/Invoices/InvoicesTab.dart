import '../../core/export_util.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../Models/PaymentModel.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';
import '../../core/i18n.dart';
import 'invoice_pdf.dart';
import 'invoice_repo.dart';

/// Invoices tab body. Real data from existing payments endpoints.
class InvoicesTab extends StatefulWidget {
  const InvoicesTab({super.key});

  @override
  State<InvoicesTab> createState() => _InvoicesTabState();
}

class _InvoicesTabState extends State<InvoicesTab> {
  final _scroll = ScrollController();
  final List<PaymentModel> _payments = [];
  int _offset = 0;
  bool _loading = false;
  bool _hasMore = true;
  String? _error;
  DateTimeRange? _range;
  final _fmt = NumberFormat.decimalPattern();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 300) _load();
    });
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading) return;
    if (reset) {
      _payments.clear();
      _offset = 0;
      _hasMore = true;
      InvoiceRepo.instance.clear();
    }
    if (!_hasMore) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await InvoiceRepo.instance.page(_offset);
      if (!mounted) return;
      setState(() {
        if (page.isEmpty) {
          _hasMore = false;
        } else {
          _payments.addAll(page);
          _offset += page.length;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load invoices. Pull down to retry.';
        _hasMore = false;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<PaymentModel> get _visible {
    if (_range == null) return _payments;
    final s = DateTime(_range!.start.year, _range!.start.month, _range!.start.day);
    final e = DateTime(_range!.end.year, _range!.end.month, _range!.end.day, 23, 59, 59);
    return _payments.where((p) {
      final d = DateTime.tryParse(p.createdAt ?? '');
      return d != null && !d.isBefore(s) && !d.isAfter(e);
    }).toList();
  }

  /// CSV or PDF of the invoices on screen. Each invoice's totals come from the
  /// same per-invoice call the invoice card uses (cached).
  Future<void> _export(List<PaymentModel> items) async {
    final kind = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text('Export ${items.length} invoice(s)',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
          ListTile(
            leading: const Icon(Icons.table_chart_outlined),
            title: const Text('Excel / CSV'),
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
    if (kind == null || !mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Expanded(child: Text('Preparing…')),
          ]),
        ),
      ),
    );
    var closed = false;
    void closeDialog() {
      if (!closed && mounted) {
        closed = true;
        Navigator.of(context, rootNavigator: true).pop();
      }
    }

    try {
      final sums = <InvoiceSummary?>[];
      for (var i = 0; i < items.length; i += 5) {
        final chunk = items.skip(i).take(5);
        sums.addAll(await Future.wait(chunk.map((p) async {
          try {
            return await InvoiceRepo.instance.summary(p);
          } catch (_) {
            return null;
          }
        })));
      }
      final df = DateFormat('dd MMM yyyy');
      const header = ['Invoice', 'Date', 'Parcels', 'Collected (COD)', 'Charges', 'You receive'];
      final rows = <List<Object?>>[];
      double totalRecv = 0;
      for (var i = 0; i < items.length; i++) {
        final s = sums[i];
        final d = DateTime.tryParse(items[i].createdAt ?? '');
        rows.add([
          '#${items[i].id}',
          d == null ? '' : df.format(d),
          s?.lines.length ?? '',
          s?.collected.round() ?? '',
          s?.fee.round() ?? '',
          s?.receivable.round() ?? '',
        ]);
        totalRecv += s?.receivable ?? 0;
      }
      final name = 'invoices_${DateFormat('yyyyMMdd').format(DateTime.now())}';
      closeDialog();
      if (kind == 'csv') {
        await ExportUtil.shareCsv(name, header, rows);
      } else {
        await ExportUtil.sharePdf(name, 'Parcelo Courier - invoices', header, rows,
            footer: ['Total received: ৳${_fmt.format(totalRecv.round())}']);
      }
    } catch (_) {
      closeDialog();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not export.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _visible;
    return RefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: ListView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppTokens.gap),
        children: [
          Row(children: [
            Expanded(child: SectionTitle(I18n.tr('Invoices'))),
            TextButton.icon(
              onPressed: items.isEmpty ? null : () => _export(items),
              icon: const Icon(Icons.ios_share, size: 18),
              label: const Text('Export'),
            ),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.date_range, size: 18),
                label: Text(_range == null
                    ? 'All dates'
                    : '${DateFormat('dd MMM').format(_range!.start)} - ${DateFormat('dd MMM yyyy').format(_range!.end)}'),
                onPressed: () async {
                  final r = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                    initialDateRange: _range,
                  );
                  if (r != null) setState(() => _range = r);
                },
              ),
            ),
            if (_range != null)
              IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => _range = null)),
          ]),
          const SizedBox(height: 12),
          AppCard(
            onTap: () => Get.toNamed('/merchant/support'),
            child: const Row(children: [
              Icon(Icons.help_outline, color: AppTokens.accent),
              SizedBox(width: 10),
              Expanded(child: Text('Problem with an invoice? Contact support.')),
              Icon(Icons.chevron_right, color: AppTokens.textMuted),
            ]),
          ),
          const SizedBox(height: 12),
          if (_error != null) AppCard(child: Text(_error!, style: const TextStyle(color: AppTokens.danger))),
          if (items.isEmpty && !_loading && _error == null)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: EmptyState(icon: Icons.receipt_long_outlined, message: 'No invoices found'),
            ),
          for (final p in items) ...[
            _InvoiceCard(payment: p, fmt: _fmt),
            const SizedBox(height: 10),
          ],
          if (_loading)
            const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
        ],
      ),
    );
  }
}

class _InvoiceCard extends StatefulWidget {
  final PaymentModel payment;
  final NumberFormat fmt;
  const _InvoiceCard({required this.payment, required this.fmt});

  @override
  State<_InvoiceCard> createState() => _InvoiceCardState();
}

class _InvoiceCardState extends State<_InvoiceCard> {
  late Future<InvoiceSummary> _future = InvoiceRepo.instance.summary(widget.payment);
  bool _open = false;

  String _date() {
    final d = DateTime.tryParse(widget.payment.createdAt ?? '');
    return d == null ? '' : DateFormat('dd-MM-yyyy').format(d);
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.fmt;
    return AppCard(
      child: FutureBuilder<InvoiceSummary>(
        future: _future,
        builder: (context, snap) {
          Widget body;
          if (snap.connectionState != ConnectionState.done) {
            body = const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))),
            );
          } else if (snap.hasError) {
            body = Row(children: [
              const Expanded(child: Text('Could not load details', style: TextStyle(color: AppTokens.danger))),
              TextButton(
                onPressed: () => setState(() => _future = InvoiceRepo.instance.summary(widget.payment)),
                child: const Text('Retry'),
              ),
            ]);
          } else {
            final s = snap.data!;
            body = Column(children: [
              _row('Receivable', '৳${f.format(s.receivable)}', bold: true),
              _row('Collected', '৳${f.format(s.collected)}'),
              _row('Fee', '৳${f.format(s.fee)}'),
              _row('Parcels', '${s.lines.length}'),
              if (_open) ...[
                const Divider(),
                for (final l in s.lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(l.trackingCode, style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(l.recipient, style: const TextStyle(color: AppTokens.textMuted, fontSize: 12)),
                        ]),
                      ),
                      Text('৳${f.format(l.receivable)}'),
                    ]),
                  ),
              ],
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => setState(() => _open = !_open),
                  child: Text(_open ? 'Hide parcels' : 'Show parcels'),
                ),
              ),
            ]);
          }
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text('Invoice #${widget.payment.id}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
              Text(_date(), style: const TextStyle(color: AppTokens.textMuted)),
            ]),
            const SizedBox(height: 8),
            body,
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: snap.hasData ? () => shareInvoicePdf(snap.data!) : null,
                icon: const Icon(Icons.picture_as_pdf, size: 18),
                label: const Text('Download PDF'),
              ),
            ),
          ]);
        },
      ),
    );
  }

  Widget _row(String l, String v, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(l, style: const TextStyle(color: AppTokens.textMuted))),
          Text(v, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
        ]),
      );
}

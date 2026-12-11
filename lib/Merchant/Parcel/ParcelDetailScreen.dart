import '../../core/parcel_store.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Network/MerchantNetwork.dart';
import '../../core/i18n.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';
import '../Deliveries/delivery_status.dart';
import 'model/track_model.dart';
import 'services/track_parcel_service.dart';

/// Single parcel screen: summary, delivery charge, recipient, rider, hub,
/// note and the tracking timeline. All from ONE existing call:
///   GET api/parcel/track/{trackingCode}  (parcel + trackInfos)
class ParcelDetailScreen extends StatefulWidget {
  const ParcelDetailScreen({super.key});

  @override
  State<ParcelDetailScreen> createState() => _ParcelDetailScreenState();
}

class _ParcelDetailScreenState extends State<ParcelDetailScreen> {
  final String _code = Get.parameters['id'] ?? Get.parameters['trackId'] ?? '';
  final _box = GetStorage();
  TrackModel? _data;
  bool _loading = true;
  bool _failed = false;
  bool _showLink = false;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    // Status and tracking steps change on the server; keep this page live.
    _timer = Timer.periodic(const Duration(seconds: 20), (_) => _load(silent: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _failed = false;
      });
    }
    try {
      final d = await TrackParcelService().getData(_code);
      if (!mounted) return;
      setState(() {
        _data = d;
        _failed = d.parcel == null;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || silent) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  // ---- helpers -------------------------------------------------------------
  String _statusTitle(Parcel p) =>
      (_box.read(p.status.toString()) ?? 'Unknown').toString();

  String _fmt(DateTime? d) =>
      d == null ? '-' : DateFormat('MMM d, yyyy, hh:mm a').format(d.toLocal());

  String _money(Object? v) {
    final n = v is num ? v : num.tryParse(v?.toString() ?? '');
    return n == null ? '৳0' : '৳${NumberFormat.decimalPattern().format(n)}';
  }

  void _copy(String text, String what) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('$what copied')));
  }

  Future<void> _call(String? phone) async {
    if (phone == null || phone.trim().isEmpty) return;
    var n = phone.trim();
    if (!n.startsWith('0') && !n.startsWith('+')) n = '0$n';
    await launchUrl(Uri.parse('tel:$n'));
  }

  String _phone(String? p) {
    if (p == null || p.trim().isEmpty) return '';
    final n = p.trim();
    return n.startsWith('0') || n.startsWith('+') ? n : '0$n';
  }

  // ---- send to customer / order again -----------------------------------
  String _msg(Parcel p) {
    final company = (_box.read('companyName') ?? '').toString().trim();
    final cod = num.tryParse(p.cod ?? '') ?? 0;
    return 'আসসালামু আলাইকুম ${p.recipientName ?? ''},\n'
        'আপনার পার্সেল (CN#$_code)${company.isEmpty ? '' : ' $company থেকে'} পাঠানো হয়েছে।\n'
        '${cod > 0 ? 'ক্যাশ অন ডেলিভারি: ৳${NumberFormat.decimalPattern().format(cod)}\n' : ''}'
        'পার্সেল ট্র্যাক করুন: $_trackUrl\n'
        'ধন্যবাদ, Parcelo Courier';
  }

  /// 01XXXXXXXXX -> 8801XXXXXXXXX (what WhatsApp expects).
  String _intl(String? raw) {
    final n = (raw ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (n.startsWith('880')) return n;
    if (n.startsWith('0')) return '88$n';
    return '880$n';
  }

  Future<void> _whatsapp(Parcel p) async {
    final ok = await launchUrl(
      Uri.parse('https://wa.me/${_intl(p.recipientPhone)}?text=${Uri.encodeComponent(_msg(p))}'),
      mode: LaunchMode.externalApplication,
    ).catchError((_) => false);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open WhatsApp.')));
    }
  }

  Future<void> _sms(Parcel p) async {
    final ok = await launchUrl(Uri.parse('sms:${_phone(p.recipientPhone)}?body=${Uri.encodeComponent(_msg(p))}'))
        .catchError((_) => false);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open messages.')));
    }
  }

  Widget _actions(Parcel p) {
    Widget btn(IconData i, String t, Color c, VoidCallback f) => Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: f,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(13)),
                  child: Icon(i, color: c),
                ),
                const SizedBox(height: 6),
                Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        );
    return AppCard(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(8, 4, 8, 0),
          child: Text('Send tracking link to customer',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        ),
        Row(children: [
          btn(Icons.chat_rounded, 'WhatsApp', const Color(0xFF25D366), () => _whatsapp(p)),
          btn(Icons.sms_outlined, 'SMS', AppTokens.info, () => _sms(p)),
          btn(Icons.ios_share, 'Share', const Color(0xFF8B5CF6), () => Share.share(_msg(p))),
          btn(Icons.replay_rounded, 'Order again', AppTokens.primary, () {
            Get.toNamed('/merchant/order/new', arguments: {
              'name': p.recipientName,
              'phone': _phone(p.recipientPhone),
              'address': p.recipientAddress,
              'cod': p.cod,
            });
          }),
        ]),
      ]),
    );
  }

  String get _trackUrl => '${MerchantNetwork.rootUrl}track/parcel/$_code';

  // ---- label (PDF, opened through the system print/share sheet) ------------
  Future<void> _label(Parcel p) async {
    try {
      final font = pw.Font.ttf(await rootBundle.load('assets/fonts/kalpurush.ttf'));
      final doc = pw.Document();
      final base = pw.TextStyle(font: font, fontSize: 13);
      final bold = pw.TextStyle(font: font, fontSize: 15, fontWeight: pw.FontWeight.bold);
      doc.addPage(pw.Page(
        pageFormat: PdfPageFormat.a6,
        margin: const pw.EdgeInsets.all(16),
        build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
            pw.Text('Parcelo Courier', style: bold),
            pw.BarcodeWidget(
                barcode: pw.Barcode.qrCode(), data: _trackUrl, width: 64, height: 64),
          ]),
          pw.Divider(),
          pw.Text('CN#$_code', style: bold),
          pw.SizedBox(height: 6),
          pw.Text('To: ${p.recipientName ?? ''}', style: base),
          pw.Text(_phone(p.recipientPhone), style: base),
          pw.Text(p.recipientAddress ?? '', style: base),
          pw.SizedBox(height: 8),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(border: pw.Border.all()),
            child: pw.Text('COD: Tk ${p.cod ?? 0}', style: bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Merchant: ${p.firstName ?? ''} ${p.lastName ?? ''}', style: base),
          if ((p.note ?? '').isNotEmpty) pw.Text('Note: ${p.note}', style: base),
        ]),
      ));
      await Printing.layoutPdf(onLayout: (_) async => doc.save(), name: 'Label_$_code');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Could not create the label')));
    }
  }

  // ---- UI --------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final p = _data?.parcel;
    return Scaffold(
      backgroundColor: AppTokens.bg,
      appBar: AppBar(
        backgroundColor: AppTokens.primary,
        foregroundColor: Colors.white,
        titleSpacing: 0,
        title: Row(children: [
          Flexible(
            child: Text('CN#$_code',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          IconButton(
            icon: const Icon(Icons.copy, size: 18),
            onPressed: () => _copy(_code, 'Consignment ID'),
          ),
        ]),
        actions: [
          _headerButton(Icons.qr_code_2, I18n.tr('Label'), p == null ? null : () => _label(p)),
          const SizedBox(width: 6),
          _headerButton(Icons.support_agent, I18n.tr('Support'),
              () => Get.toNamed('/merchant/support')),
          const SizedBox(width: 10),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_failed || p == null)
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Text('Could not load this parcel.'),
                    TextButton(onPressed: _load, child: const Text('Retry')),
                  ]),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppTokens.gap),
                    children: [
                      _summary(p),
                      const SizedBox(height: 12),
                      _actions(p),
                      const SizedBox(height: 12),
                      _recipient(p),
                      const SizedBox(height: 12),
                      _rider(p),
                      if ((p.note ?? '').trim().isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _note(p),
                      ],
                      const SizedBox(height: 12),
                      _timeline(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
    );
  }

  Widget _headerButton(IconData icon, String label, VoidCallback? onTap) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white70),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: const Size(0, 34),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _kv(String k, String v) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(k, style: const TextStyle(color: AppTokens.textMuted, fontSize: 12)),
          const SizedBox(height: 3),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
      );

  Widget _summary(Parcel p) {
    final title = _statusTitle(p);
    final tone = DeliveryStatus.toneOf(DeliveryStatus.groupOf(title));
    final paid = p.merchantpayStatus;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('Status', style: TextStyle(color: AppTokens.textMuted)),
          const SizedBox(width: 8),
          StatusChip(title, tone: tone),
          if (paid == '1') ...[
            const SizedBox(width: 6),
            const StatusChip('Paid', tone: ChipTone.success),
          ],
          const Spacer(),
          Text('COD: ${_money(p.cod)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ]),
        Builder(builder: (_) {
          final was = ParcelStore.instance.codBeforeCancel(p.trackingCode, p.cod);
          if (was <= 0) return const SizedBox.shrink();
          return Align(
            alignment: Alignment.centerRight,
            child: Text('Amount before cancel: ${_money(was)}',
                style: const TextStyle(color: AppTokens.danger, fontWeight: FontWeight.w600)),
          );
        }),
        const SizedBox(height: 14),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _kv('Booking date', _fmt(p.createdAt)),
          _kv('Invoice', (p.invoiceNo ?? p.paymentInvoice ?? '-').toString()),
          _kv('Weight', '${p.productWeight ?? '-'} KG'),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: Text('Tracking code: ${p.trackingCode ?? _code}',
                style: const TextStyle(color: AppTokens.textMuted, fontSize: 13)),
          ),
          InkWell(
            onTap: () => _copy(p.trackingCode ?? _code, 'Tracking code'),
            child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.copy, size: 16, color: AppTokens.primary)),
          ),
        ]),
        const SizedBox(height: 8),
        const Text('Tracking link', style: TextStyle(fontSize: 13)),
        const SizedBox(height: 4),
        InkWell(
          onTap: () => setState(() => _showLink = !_showLink),
          child: _showLink
              ? Row(children: [
                  Expanded(
                    child: Text(_trackUrl,
                        style: const TextStyle(color: AppTokens.info, fontSize: 13)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 16, color: AppTokens.primary),
                    onPressed: () => _copy(_trackUrl, 'Tracking link'),
                  ),
                ])
              : const Row(children: [
                  Text('Tap to see', style: TextStyle(color: AppTokens.textMuted)),
                  SizedBox(width: 6),
                  Icon(Icons.visibility_outlined, size: 18, color: AppTokens.textMuted),
                ]),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: AppTokens.border),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(children: [
            _feeRow('Delivery charge', _money(p.deliveryCharge)),
            if (num.tryParse(p.codCharge ?? '') != null && num.parse(p.codCharge!) > 0)
              _feeRow('COD charge', _money(p.codCharge)),
            const Divider(height: 18),
            _feeRow('You receive', _money(_receive(p)), strong: true),
          ]),
        ),
      ]),
    );
  }

  num _receive(Parcel p) {
    final cod = num.tryParse(p.cod ?? '') ?? 0;
    final del = num.tryParse(p.deliveryCharge ?? '') ?? 0;
    final cc = num.tryParse(p.codCharge ?? '') ?? 0;
    // deliveryCharge on the server already includes the COD fee in some
    // setups; if merchantAmount is provided by the server prefer that.
    final server = num.tryParse(p.merchantAmount ?? '');
    if (server != null && server > 0) return server;
    return cod - del - cc;
  }

  Widget _feeRow(String l, String v, {bool strong = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(l, style: const TextStyle(color: AppTokens.textMuted))),
          Text(v,
              style: TextStyle(
                  fontSize: strong ? 18 : 15,
                  fontWeight: strong ? FontWeight.w800 : FontWeight.w600)),
        ]),
      );

  Widget _phoneRow(String phone, {bool call = true}) {
    return Row(children: [
      const Icon(Icons.phone_outlined, color: AppTokens.textMuted),
      const SizedBox(width: 12),
      Text(phone, style: const TextStyle(fontSize: 16)),
      const SizedBox(width: 8),
      InkWell(
        onTap: () => _copy(phone, 'Number'),
        child: const Padding(
            padding: EdgeInsets.all(4),
            child: Icon(Icons.copy, size: 18, color: AppTokens.primary)),
      ),
      const Spacer(),
      if (call)
        Material(
          color: AppTokens.primarySoft,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _call(phone),
            child: const Padding(
                padding: EdgeInsets.all(10),
                child: Icon(Icons.call, color: AppTokens.primary)),
          ),
        ),
    ]);
  }

  Widget _recipient(Parcel p) {
    final g = DeliveryStatus.groupOf(_statusTitle(p));
    final canEdit = g == DeliveryGroup.active ||
        g == DeliveryGroup.risky ||
        g == DeliveryGroup.noEntry;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(
              child: Text('Recipient info',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
          if (canEdit)
            TextButton.icon(
              onPressed: () => Get.toNamed('/merchant/parcel/edit/$_code')
                  ?.then((_) => _load()),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit'),
            ),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          const Icon(Icons.person_outline, color: AppTokens.textMuted),
          const SizedBox(width: 12),
          Expanded(
              child: Text(p.recipientName ?? '-',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
        ]),
        const SizedBox(height: 12),
        _phoneRow(_phone(p.recipientPhone)),
        if ((p.secondaryPhone ?? '').trim().isNotEmpty) ...[
          const SizedBox(height: 10),
          _phoneRow(_phone(p.secondaryPhone)),
        ],
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.location_on_outlined, color: AppTokens.textMuted),
          const SizedBox(width: 12),
          Expanded(
              child: Text(p.recipientAddress ?? '-',
                  style: const TextStyle(fontSize: 15))),
        ]),
        if ((p.reciveZone ?? '').trim().isNotEmpty) ...[
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.map_outlined, color: AppTokens.textMuted),
            const SizedBox(width: 12),
            Text('Zone: ', style: const TextStyle(fontSize: 15)),
            Expanded(
                child: Text(p.reciveZone!,
                    style: const TextStyle(color: AppTokens.textMuted, fontSize: 15))),
          ]),
        ],
      ]),
    );
  }

  Widget _rider(Parcel p) {
    final name = (p.deliverymanName ?? '').trim();
    final phone = _phone(p.deliverymanPhone);
    final pickName = (p.pickupmanName ?? '').trim();
    final pickPhone = _phone(p.pickupmanPhone);
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Rider info',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        if (name.isEmpty)
          const Text('No rider assigned yet.',
              style: TextStyle(color: AppTokens.textMuted))
        else ...[
          Row(children: [
            const Icon(Icons.two_wheeler, color: AppTokens.textMuted),
            const SizedBox(width: 12),
            Expanded(
                child: Text(name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
          ]),
          if (phone.isNotEmpty) ...[
            const SizedBox(height: 12),
            _phoneRow(phone),
          ],
        ],
        if (pickName.isNotEmpty) ...[
          const Divider(height: 24),
          const Text('Pickup man',
              style: TextStyle(color: AppTokens.textMuted, fontSize: 12)),
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.person_pin_circle_outlined, color: AppTokens.textMuted),
            const SizedBox(width: 12),
            Expanded(child: Text(pickName, style: const TextStyle(fontSize: 15))),
          ]),
          if (pickPhone.isNotEmpty) ...[
            const SizedBox(height: 10),
            _phoneRow(pickPhone),
          ],
        ],
      ]),
    );
  }

  Widget _note(Parcel p) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Note',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(p.note!.trim(), style: const TextStyle(fontSize: 15)),
        ]),
      );

  Widget _timeline() {
    final items = [...?_data?.trackInfos];
    items.sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Tracking',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        if (items.isEmpty)
          const Text('No tracking updates yet.',
              style: TextStyle(color: AppTokens.textMuted)),
        for (var i = 0; i < items.length; i++) _step(items[i], i == 0, i == items.length - 1),
      ]),
    );
  }

  Widget _step(TrackInfo t, bool first, bool last) {
    final note = t.note ?? '';
    final lower = note.toLowerCase();
    IconData icon = Icons.check;
    if (lower.contains('deliver')) {
      icon = Icons.inventory_2_outlined;
    } else if (lower.contains('rider') || lower.contains('assign')) {
      icon = Icons.two_wheeler;
    } else if (lower.contains('cancel') || lower.contains('return')) {
      icon = Icons.undo;
    }
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 40,
          child: Column(children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: first ? AppTokens.primary : AppTokens.primarySoft,
              child: Icon(icon, size: 17, color: first ? Colors.white : AppTokens.primary),
            ),
            if (!last)
              Expanded(
                child: Container(width: 2, color: AppTokens.border),
              ),
          ]),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(note,
                  style: TextStyle(
                      fontSize: 15, fontWeight: first ? FontWeight.w700 : FontWeight.w500)),
              const SizedBox(height: 3),
              Text(_fmt(t.createdAt),
                  style: const TextStyle(color: AppTokens.primary, fontSize: 13)),
            ]),
          ),
        ),
      ]),
    );
  }
}

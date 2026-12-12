import '../../core/parcel_store.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../GlobalUtils/data_parser.dart';
import 'services/districts_service.dart';
import 'services/get_are_service.dart';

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
  String? _distName;
  String? _areaName;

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
      if (d.parcel != null) _resolveGeo(d.parcel!);
    } catch (_) {
      if (!mounted || silent) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  /// The tracking call only has district / thana ids: look the names up.
  Future<void> _resolveGeo(Parcel p) async {
    final did = int.tryParse(p.upDistrictId ?? '');
    final aid = int.tryParse(p.areaId ?? '');
    if (did == null) return;
    try {
      final r = await http.get(Uri.parse('${MerchantNetwork.rootUrl}api/merchant/delivery-items'));
      final packages = (json.decode(r.body)['packages'] ?? []) as List;
      String? dn;
      for (final pk in packages) {
        final id = DataParser.toInt(pk['id']);
        if (id == null) continue;
        try {
          final m = await DistrictsService().fetchDistricts(divisionId: id, isFromRegister: false);
          for (final d in m.districtList ?? []) {
            if (d.id == did) dn = (d.name ?? '').toString();
          }
        } catch (_) {}
        if (dn != null) break;
      }
      String? an;
      if (aid != null) {
        final m = await GetAreaService().fetchGetArea(districtId: did);
        for (final a in m.areaList ?? []) {
          if (a.id == aid) an = (a.name ?? '').toString();
        }
      }
      if (mounted) setState(() {
        _distName = dn;
        _areaName = an;
      });
    } catch (_) {}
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
        backgroundColor: AppTokens.bg,
        foregroundColor: AppTokens.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('Parcel journey', style: TextStyle(fontWeight: FontWeight.w800)),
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
                    padding: const EdgeInsets.fromLTRB(AppTokens.gap, 4, AppTokens.gap, 24),
                    children: [
                      _hero(p),
                      const SizedBox(height: 14),
                      _receipt(p),
                      const SizedBox(height: 14),
                      _actions(p),
                      const SizedBox(height: 14),
                      _recipient(p),
                      const SizedBox(height: 14),
                      _rider(p),
                      if ((p.note ?? '').trim().isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _note(p),
                      ],
                      const SizedBox(height: 14),
                      _timeline(),
                    ],
                  ),
                ),
    );
  }

  // ---- journey stage -----------------------------------------------------------
  static const _stages = ['Booked', 'Picked up', 'At hub', 'On the way', 'Delivered'];

  /// 0..4, from the current status and everything written in the tracking log.
  int _stage(Parcel p) {
    final texts = <String>[_statusTitle(p), for (final t in _data?.trackInfos ?? <TrackInfo>[]) t.note ?? ''];
    var best = 0;
    for (final raw in texts) {
      final t = raw.toLowerCase();
      var st = 0;
      if (t.contains('out for') || t.contains('assign') || t.contains('rider') || t.contains('on the way')) {
        st = 3;
      } else if (t.contains('hub') || t.contains('transit') || t.contains('sort') || t.contains('warehouse')) {
        st = 2;
      } else if (t.contains('pick') || t.contains('received')) {
        st = 1;
      } else if (t.contains('deliver') && !t.contains('hub')) {
        st = 4;
      }
      if (st > best) best = st;
    }
    if (DeliveryStatus.groupOf(_statusTitle(p)) == DeliveryGroup.completed) return 4;
    return best;
  }

  Widget _heroButton(IconData icon, String label, VoidCallback? onTap) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(height: 3),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }

  Widget _hero(Parcel p) {
    final title = _statusTitle(p);
    final group = DeliveryStatus.groupOf(title);
    final lost = group == DeliveryGroup.returned || group == DeliveryGroup.cancelled;
    final stage = _stage(p);
    final dark = lost ? const [Color(0xFF7F1D1D), Color(0xFFB91C1C)] : const [Color(0xFF03402F), AppTokens.primary];
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(colors: dark, begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Stack(children: [
        Positioned(
          right: -40,
          top: -40,
          child: Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.09), width: 22),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              InkWell(
                onTap: () => _copy(p.trackingCode ?? _code, 'Consignment ID'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(20)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('CN# ${p.trackingCode ?? _code}',
                        style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700)),
                    const SizedBox(width: 6),
                    const Icon(Icons.copy_rounded, size: 13, color: Colors.white70),
                  ]),
                ),
              ),
              const Spacer(),
              if (p.merchantpayStatus == '1')
                const StatusChip('Paid', tone: ChipTone.success),
            ]),
            const SizedBox(height: 14),
            Text(title,
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800, height: 1.1)),
            const SizedBox(height: 4),
            Text('Booked ${_fmt(p.createdAt)}',
                style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
            const SizedBox(height: 18),
            if (lost)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(14)),
                child: Row(children: [
                  const Icon(Icons.undo_rounded, color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                        group == DeliveryGroup.returned
                            ? 'This parcel is coming back to you.'
                            : 'This parcel was cancelled.',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
                ]),
              )
            else
              _journey(stage),
            const SizedBox(height: 16),
            Row(children: [
              _heroButton(Icons.qr_code_2_rounded, I18n.tr('Label'), () => _label(p)),
              const SizedBox(width: 8),
              _heroButton(Icons.call_rounded, 'Call', () => _callRecipient(p)),
              const SizedBox(width: 8),
              _heroButton(Icons.support_agent_rounded, I18n.tr('Support'), () => Get.toNamed('/merchant/support')),
            ]),
          ]),
        ),
      ]),
    );
  }

  Future<void> _callRecipient(Parcel p) async {
    final n = _phone(p.recipientPhone);
    if (n.isEmpty) return;
    try {
      await launchUrl(Uri.parse('tel:$n'));
    } catch (_) {}
  }

  /// Five stops on a route. The courier badge sits on the current stop.
  Widget _journey(int stage) {
    const red = Color(0xFFF42B45); // the red speed line of the logo
    return Column(children: [
      SizedBox(
        height: 38,
        child: Row(children: [
          for (var i = 0; i < _stages.length; i++) ...[
            if (i > 0)
              Expanded(
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    color: i <= stage ? Colors.white : Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            if (i == stage)
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: red,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: Icon(i == 4 ? Icons.check_rounded : Icons.two_wheeler_rounded, color: Colors.white, size: 20),
              )
            else
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < stage ? Colors.white : Colors.transparent,
                  border: Border.all(color: i < stage ? Colors.white : Colors.white54, width: 2),
                ),
                child: i < stage ? const Icon(Icons.check, size: 12, color: AppTokens.primaryDark) : null,
              ),
          ],
        ]),
      ),
      const SizedBox(height: 6),
      Row(children: [
        for (var i = 0; i < _stages.length; i++)
          Expanded(
            child: Text(_stages[i],
                textAlign: i == 0 ? TextAlign.left : (i == _stages.length - 1 ? TextAlign.right : TextAlign.center),
                style: TextStyle(
                    color: i <= stage ? Colors.white : Colors.white54,
                    fontSize: 10.5,
                    fontWeight: i == stage ? FontWeight.w800 : FontWeight.w500)),
          ),
      ]),
    ]);
  }

  Widget _stub(String k, String v) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(k, style: const TextStyle(color: AppTokens.textMuted, fontSize: 11.5)),
          const SizedBox(height: 2),
          Text(v, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      );

  /// Ticket-style summary: details on top, a tear line, then the money.
  Widget _receipt(Parcel p) {
    final was = ParcelStore.instance.codBeforeCancel(p.trackingCode, p.cod);
    final hasCodFee = (num.tryParse(p.codCharge ?? '') ?? 0) > 0;
    return Container(
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTokens.border),
      ),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _stub('Invoice', (p.invoiceNo ?? p.paymentInvoice ?? '-').toString()),
            _stub('Weight', '${p.productWeight ?? '-'} kg'),
            _stub('Cash to collect', _money(p.cod)),
          ]),
        ),
        Row(children: [
          Container(
            width: 12,
            height: 24,
            decoration: const BoxDecoration(
              color: AppTokens.bg,
              borderRadius: BorderRadius.horizontal(right: Radius.circular(12)),
            ),
          ),
          const Expanded(child: _Tear()),
          Container(
            width: 12,
            height: 24,
            decoration: const BoxDecoration(
              color: AppTokens.bg,
              borderRadius: BorderRadius.horizontal(left: Radius.circular(12)),
            ),
          ),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
          child: Column(children: [
            if (was > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _feeRow('Amount before cancel', _money(was)),
              ),
            _feeRow('Delivery charge', _money(p.deliveryCharge)),
            if (hasCodFee) _feeRow('COD charge', _money(p.codCharge)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: AppTokens.primarySoft, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                const Expanded(
                  child: Text('You receive', style: TextStyle(fontWeight: FontWeight.w700, color: AppTokens.primaryDark)),
                ),
                Text(_money(_receive(p)),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTokens.primaryDark)),
              ]),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () => setState(() => _showLink = !_showLink),
              child: Row(children: [
                const Icon(Icons.link_rounded, size: 18, color: AppTokens.textMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(_showLink ? _trackUrl : 'Customer tracking link',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: _showLink ? AppTokens.info : AppTokens.textMuted, fontSize: 13)),
                ),
                if (_showLink)
                  InkWell(
                    onTap: () => _copy(_trackUrl, 'Tracking link'),
                    child: const Padding(
                        padding: EdgeInsets.all(4), child: Icon(Icons.copy_rounded, size: 16, color: AppTokens.primary)),
                  )
                else
                  const Icon(Icons.visibility_outlined, size: 18, color: AppTokens.textMuted),
              ]),
            ),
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

  Widget _chipInfo(IconData icon, String label, String value) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppTokens.bg, borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            Icon(icon, size: 20, color: AppTokens.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: const TextStyle(color: AppTokens.textMuted, fontSize: 11.5)),
                Text(value.isEmpty ? '-' : value,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              ]),
            ),
          ]),
        ),
      );

  Widget _recipient(Parcel p) {
    final g = DeliveryStatus.groupOf(_statusTitle(p));
    final canEdit = g == DeliveryGroup.active || g == DeliveryGroup.risky || g == DeliveryGroup.noEntry;
    // District and thana names come from the parcel list (the tracking call has only their ids).
    final listed = ParcelStore.instance.items.firstWhereOrNull((e) => e.trackingCode == (p.trackingCode ?? _code));
    final district = (_distName ?? listed?.district?.name ?? '').trim();
    final thana = (_areaName ?? listed?.area?.name ?? '').trim();
    final name = (p.recipientName ?? '').trim();
    final phone = _phone(p.recipientPhone);
    return Container(
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTokens.border),
      ),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          decoration: const BoxDecoration(
            color: AppTokens.primarySoft,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: Row(children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppTokens.primary,
              child: Text(name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Recipient', style: TextStyle(color: AppTokens.textMuted, fontSize: 12)),
                Text(name.isEmpty ? '-' : name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              ]),
            ),
            if (canEdit)
              FilledButton.icon(
                onPressed: () => Get.toNamed('/merchant/parcel/edit/$_code')?.then((_) => _load()),
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Edit'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTokens.primary,
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _phoneRow(phone),
            if ((p.secondaryPhone ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              _phoneRow(_phone(p.secondaryPhone)),
            ],
            const SizedBox(height: 14),
            Row(children: [
              _chipInfo(Icons.location_city_outlined, 'District', district),
              const SizedBox(width: 10),
              _chipInfo(Icons.pin_drop_outlined, 'Thana / area', thana),
            ]),
            const SizedBox(height: 14),
            const Text('Address', style: TextStyle(color: AppTokens.textMuted, fontSize: 12)),
            const SizedBox(height: 4),
            Text((p.recipientAddress ?? '-').trim(), style: const TextStyle(fontSize: 15, height: 1.45)),
            if ((p.reciveZone ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(children: [
                const Icon(Icons.map_outlined, size: 18, color: AppTokens.textMuted),
                const SizedBox(width: 8),
                Text('Zone: ${p.reciveZone}', style: const TextStyle(color: AppTokens.textMuted)),
              ]),
            ],
          ]),
        ),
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
        Row(children: [
          const Expanded(
            child: Text('Journey log', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ),
          Text('${items.length} updates', style: const TextStyle(color: AppTokens.textMuted, fontSize: 12.5)),
        ]),
        const SizedBox(height: 14),
        if (items.isEmpty) const Text('No tracking updates yet.', style: TextStyle(color: AppTokens.textMuted)),
        for (var i = 0; i < items.length; i++) _step(items[i], i == 0, i == items.length - 1),
      ]),
    );
  }

  /// Time on the left, a rail with square stops, the event on the right.
  Widget _step(TrackInfo t, bool first, bool last) {
    final d = t.createdAt?.toLocal();
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 62,
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(d == null ? '-' : DateFormat('hh:mm a').format(d),
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: first ? AppTokens.primary : AppTokens.text)),
            Text(d == null ? '' : DateFormat('dd MMM').format(d),
                style: const TextStyle(fontSize: 11.5, color: AppTokens.textMuted)),
          ]),
        ),
        SizedBox(
          width: 28,
          child: Column(children: [
            const SizedBox(height: 3),
            Container(
              width: first ? 14 : 10,
              height: first ? 14 : 10,
              decoration: BoxDecoration(
                color: first ? AppTokens.primary : AppTokens.surface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: first ? AppTokens.primary : AppTokens.textMuted, width: 2),
              ),
            ),
            if (!last) Expanded(child: Container(width: 2, color: AppTokens.border)),
          ]),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: first ? AppTokens.primarySoft : AppTokens.bg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(t.note ?? '',
                  style: TextStyle(fontSize: 14.5, fontWeight: first ? FontWeight.w700 : FontWeight.w500)),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Dashed tear line of the ticket.
class _Tear extends StatelessWidget {
  const _Tear();
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, c) {
        final n = (c.maxWidth / 9).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [for (var i = 0; i < n; i++) Container(width: 5, height: 2, color: AppTokens.border)],
        );
      });
}

import '../Deliveries/delivery_status.dart';
import '../../core/order_templates.dart';
import 'dart:async';
import 'dart:convert';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import '../../core/parcel_store.dart';
import '../../Models/ParcelModel.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../GlobalUtils/data_parser.dart';
import '../../core/i18n.dart';
import '../../Models/charge_model.dart';
import '../../Models/quick_tech_customer_info_model.dart';
import '../../Network/MerchantNetwork.dart';
import '../../Network/calculate_services.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';
import '../Parcel/models/districts_model.dart';
import '../Parcel/models/get_area_model.dart';
import '../Parcel/services/districts_service.dart';
import '../Parcel/services/get_are_service.dart';
import '../controller/quick_tech_news_contorller.dart';
import 'address_detector.dart';
import 'message_parser.dart';

/// New "Create order" screen. Uses exactly the same endpoints and payload
/// mapping as the old QuickTechIT_CreateParcel (kept untouched as a fallback):
///   GET  api/merchant/delivery-items          -> services / items / packages
///   GET  api/merchant/get_district_by_package_id/{package}
///   GET  api/merchant/get_area/{district}
///   POST api/merchant/delivery-charge/calculate (costCalculateService)
///   POST api/merchant/api-parcel/create        (createRedBugParcel)
class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _news = Get.put(QuickTechNewsController());

  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _weight = TextEditingController();
  final _cod = TextEditingController(text: '0');
  final _merchantOrderId = TextEditingController(); // sent as invoice_id
  final _lot = TextEditingController();
  final _note = TextEditingController();
  final _itemDesc = TextEditingController();
  int _qty = 1;

  List<dynamic> _services = [];
  List<dynamic> _items = [];
  List<dynamic> _packages = [];
  int? _serviceId;
  int? _itemId;
  int _itemCharge = 0;
  int? _packageId;

  List<DistrictList> _districts = [];
  List<AreaList> _areas = [];
  int? _districtId;
  int? _areaId;
  String? _districtName;
  String? _areaName;
  // Auto-detection of district / police station from the address text.
  final Map<int, List<DistrictList>> _districtsByPackage = {};
  Timer? _addrDebounce;
  bool _showManual = false;
  bool _manualPicked = false; // user chose by hand: stop overriding
  String? _detectNote;
  Key _districtKey = UniqueKey();
  Key _areaKey = UniqueKey();

  ChargeCalculateModel? _charge;
  bool _calculating = false;
  bool _loadingOptions = true;
  String? _optionsError;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // "Order again" from a parcel: start with that customer's details.
    final a = Get.arguments;
    if (a is Map) {
      _name.text = (a['name'] ?? '').toString();
      _phone.text = (a['phone'] ?? '').toString();
      _address.text = (a['address'] ?? '').toString();
      final c = (a['cod'] ?? '').toString();
      if (c.isNotEmpty && c != 'null') _cod.text = c.split('.').first;
    }
    _loadOptions();
    _address.addListener(_onAddressChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _addrDebounce?.cancel();
    for (final c in [_name, _phone, _address, _weight, _cod, _merchantOrderId, _lot, _note, _itemDesc]) {
      c.dispose();
    }
    super.dispose();
    _news.customerInfoData.value = QuickTechCustomerInfoModel();
  }

  Future<void> _loadOptions() async {
    setState(() {
      _loadingOptions = true;
      _optionsError = null;
    });
    try {
      final r = await http.get(Uri.parse('${MerchantNetwork.rootUrl}api/merchant/delivery-items'));
      if (r.statusCode != 200) throw Exception('status ${r.statusCode}');
      final data = json.decode(r.body) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _services = data['services'] ?? [];
        _items = data['items'] ?? [];
        _packages = data['packages'] ?? [];
        if (_services.isNotEmpty) _serviceId = DataParser.toInt(_services[0]['id']);
        if (_items.isNotEmpty) {
          _itemId = DataParser.toInt(_items[0]['id']);
          _itemCharge = DataParser.toInt(_items[0]['charge']) ?? 0;
        }
        _loadingOptions = false;
      });
      if (_address.text.trim().isNotEmpty) _autoDetectArea(); // prefilled (Order again)
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingOptions = false;
        _optionsError = 'Could not load delivery options.';
      });
    }
  }

  void _scheduleCharge() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _calcCharge);
  }

  Future<void> _calcCharge() async {
    if (_serviceId == null || _packageId == null || _itemId == null) {
      if (_charge != null && mounted) setState(() => _charge = null);
      return;
    }
    setState(() => _calculating = true);
    try {
      final res = await costCalculateService(
        service: _serviceId.toString(),
        packId: _packageId.toString(),
        cod: _cod.text.trim().isEmpty ? '0' : _cod.text.trim(),
        weightId: _weight.text.trim().isEmpty ? '0' : _weight.text.trim(),
        item: _itemId.toString(),
      );
      if (mounted) setState(() => _charge = res);
    } catch (_) {
      // keep previous value; user can still submit
    } finally {
      if (mounted) setState(() => _calculating = false);
    }
  }

  Future<void> _loadDistricts() async {
    if (_packageId == null) return;
    try {
      final m = await DistrictsService().fetchDistricts(divisionId: _packageId!, isFromRegister: false);
      if (mounted) setState(() => _districts = m.districtList ?? []);
    } catch (_) {}
  }

  Future<void> _loadAreas() async {
    if (_districtId == null) return;
    try {
      final m = await GetAreaService().fetchGetArea(districtId: _districtId!);
      if (mounted) setState(() => _areas = m.areaList ?? []);
    } catch (_) {}
  }

  void _onAddressChanged() {
    _addrDebounce?.cancel();
    _addrDebounce = Timer(const Duration(milliseconds: 700), _autoDetectArea);
  }

  Future<List<DistrictList>> _districtsFor(int packageId) async {
    final cached = _districtsByPackage[packageId];
    if (cached != null && cached.isNotEmpty) return cached;
    try {
      final m = await DistrictsService().fetchDistricts(divisionId: packageId, isFromRegister: false);
      final l = m.districtList ?? <DistrictList>[];
      if (l.isNotEmpty) _districtsByPackage[packageId] = l; // never remember an empty/failed answer
      return l;
    } catch (_) {
      return [];
    }
  }

  /// Reads the address box and picks zone, district and police station.
  Future<void> _autoDetectArea() async {
    if (!mounted || _manualPicked || _packages.isEmpty) return;
    final text = _address.text.trim();
    if (text.length < 6) return;
    ParsedAddress p;
    try {
      p = AddressDetector.parse(text);
    } catch (_) {
      return;
    }

    // Fill name / phone from a pasted message, only into empty boxes.
    var changed = false;
    if (_name.text.trim().isEmpty && p.name != null) {
      _name.text = p.name!;
      changed = true;
    }
    if (_phone.text.trim().isEmpty && p.phone != null) {
      _phone.text = p.phone!;
      _news.getCustomerData(number: p.phone!);
      changed = true;
    }

    // Which zones to look in: the chosen one, otherwise all of them.
    final allIds = _packages.map((e) => DataParser.toInt(e['id'])).whereType<int>().toList();
    final ids = _packageId != null ? [_packageId!, ...allIds.where((e) => e != _packageId)] : allIds;

    int? foundPackage;
    DistrictList? foundDistrict;
    await Future.wait(ids.map(_districtsFor));
    if (!mounted) return;
    for (final id in ids) {
      final list = _districtsByPackage[id] ?? const <DistrictList>[];
      DistrictList? d;
      if (p.district != null) {
        d = AddressDetector.best<DistrictList>(p.district!, list, (e) => e.name, loose: true);
      }
      d ??= AddressDetector.bestFromTokens<DistrictList>(p.tokens, list, (e) => e.name);
      if (d != null) {
        foundPackage = id;
        foundDistrict = d;
        break;
      }
    }

    if (foundDistrict == null || foundPackage == null) {
      if (!mounted) return;
      setState(() {
        _detectNote = 'Could not detect the area. Please choose it below.';
        _showManual = true;
      });
      return;
    }

    final districtId = DataParser.toInt(foundDistrict.id);
    List<AreaList> areas = [];
    if (districtId != null) {
      try {
        areas = (await GetAreaService().fetchGetArea(districtId: districtId)).areaList ?? [];
      } catch (_) {}
    }
    if (!mounted) return;

    AreaList? area;
    if (p.thana != null) {
      area = AddressDetector.best<AreaList>(p.thana!, areas, (e) => e.name, loose: true);
    }
    area ??= AddressDetector.bestFromTokens<AreaList>(p.tokens, areas, (e) => e.name);

    final packageChanged = _packageId != foundPackage;
    setState(() {
      _packageId = foundPackage;
      _districts = _districtsByPackage[foundPackage] ?? [];
      _districtId = districtId;
      _districtName = foundDistrict!.name;
      _areas = areas;
      _areaId = area == null ? null : DataParser.toInt(area.id);
      _areaName = area?.name;
      _districtKey = UniqueKey();
      _areaKey = UniqueKey();
      _detectNote = area == null
          ? 'District found. Police station not found, please choose it.'
          : null;
      _showManual = area == null;
    });
    if (packageChanged || changed) _scheduleCharge();
  }

  String _zoneName() {
    for (final e in _packages) {
      if (DataParser.toInt(e['id']) == _packageId) return e['title'].toString();
    }
    return '';
  }

  Widget _areaBlock() {
    final has = _districtName != null;
    final summary = has
        ? [_zoneName(), _districtName, _areaName].where((e) => e != null && e.toString().isNotEmpty).join('  ›  ')
        : 'Type or paste the address above. Zone, district and police station are filled in automatically.';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _label('Delivery area'),
      Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        decoration: BoxDecoration(
          color: has ? AppTokens.primarySoft : AppTokens.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: has ? AppTokens.primary : AppTokens.border),
        ),
        child: Row(children: [
          Icon(has ? Icons.check_circle : Icons.location_searching, size: 20, color: has ? AppTokens.primary : AppTokens.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(summary,
                style: TextStyle(
                    fontWeight: has ? FontWeight.w700 : FontWeight.w400,
                    color: has ? AppTokens.text : AppTokens.textMuted)),
          ),
          TextButton(
            onPressed: () => setState(() => _showManual = !_showManual),
            child: Text(_showManual ? 'Hide' : 'Change'),
          ),
        ]),
      ),
      if (_detectNote != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(_detectNote!, style: const TextStyle(color: AppTokens.danger, fontSize: 12)),
        ),
      if (_showManual) ...[
        const SizedBox(height: 12),
        _label('Delivery zone'),
        _dropdown(_packages, _packageId, (v) async {
          setState(() {
            _packageId = v;
            _districts = [];
            _areas = [];
            _districtId = _areaId = null;
            _districtName = _areaName = null;
            _districtKey = UniqueKey();
            _areaKey = UniqueKey();
          });
          _scheduleCharge();
          await _loadDistricts();
        }, hint: 'Select zone', required: true),
        const SizedBox(height: 12),
        _label('District (optional)'),
        _search(
          key: _districtKey,
          hint: 'Select district',
          selected: _districtName,
          source: () async {
            if (_packageId == null) return [];
            if (_districts.isEmpty) await _loadDistricts();
            return _districts.where((e) => e.name != null).map((e) => e.name!).toList();
          },
          onPick: (v) async {
            if (v == null) return;
            final d = _districts.firstWhere((e) => e.name == v);
            setState(() {
              _manualPicked = true;
              _districtName = v;
              _districtId = DataParser.toInt(d.id);
              _areas = [];
              _areaId = null;
              _areaName = null;
              _areaKey = UniqueKey();
            });
            await _loadAreas();
          },
        ),
        const SizedBox(height: 12),
        _label('Police station (optional)'),
        _search(
          key: _areaKey,
          hint: 'Select police station',
          selected: _areaName,
          source: () async {
            if (_districtId == null) return [];
            if (_areas.isEmpty) await _loadAreas();
            return _areas.where((e) => e.name != null).map((e) => e.name!).toList();
          },
          onPick: (v) {
            if (v == null) return;
            final a = _areas.firstWhere((e) => e.name == v);
            setState(() {
              _manualPicked = true;
              _areaName = v;
              _areaId = DataParser.toInt(a.id);
            });
          },
        ),
      ],
    ]);
  }

  bool _submitting = false;

  static String _norm(String? s) {
    var d = (s ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('880')) d = d.substring(3);
    if (d.startsWith('0')) d = d.substring(1);
    return d;
  }

  /// A parcel to the same phone number created in the last 24 hours
  /// (cancelled parcels do not count).
  Parcels? _recentDuplicate() {
    final n = _norm(_phone.text);
    if (n.isEmpty) return null;
    final now = DateTime.now();
    for (final p in ParcelStore.instance.items) {
      if (_norm(p.recipientPhone) != n) continue;
      if (StatusNames.title(p.status).toLowerCase().contains('cancel')) continue;
      final d = DateTime.tryParse(p.createdAt ?? '');
      if (d == null) continue;
      if (now.difference(d) < const Duration(hours: 24)) return p;
    }
    return null;
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (_packageId == null) {
      setState(() {
        _showManual = true;
        _detectNote = 'Please choose the delivery zone.';
      });
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    _submitting = true;
    try {
      // Pick up orders made elsewhere (web panel, another phone) first.
      // Best effort only: a slow or failed refresh must never stop the order.
      if (ParcelStore.instance.items.isNotEmpty) {
        try {
          await ParcelStore.instance.refreshRecent(pages: 2).timeout(const Duration(seconds: 5));
        } catch (_) {}
      }
      final dup = _recentDuplicate();
      if (dup != null) {
        if (!mounted) return;
        final at = DateTime.tryParse(dup.createdAt ?? '');
        final left = at == null ? null : const Duration(hours: 24) - DateTime.now().difference(at);
        await showDialog<void>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('Already ordered'),
            content: Text(
                'A parcel for ${_phone.text.trim()} was already created in the last 24 hours '
                '(CN#${dup.trackingCode ?? ''}). The same number can be used again after '
                '${left == null ? '24 hours' : '${left.inHours}h ${left.inMinutes % 60}m'}.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK')),
              TextButton(
                onPressed: () {
                  Navigator.pop(c);
                  Get.toNamed('/merchant/parcel/details/${dup.trackingCode}');
                },
                child: const Text('View parcel'),
              ),
            ],
          ),
        );
        return;
      }
      await _create();
    } finally {
      _submitting = false;
    }
  }

  Future<void> _create() async {
    final ok = await MerchantNetwork().createRedBugParcel(
      cod: _cod.text,
      selfPrice: _merchantOrderId.text,
      recipientName: _name.text,
      address: _address.text,
      phone: _phone.text,
      lot: _lot.text.isNotEmpty ? _lot.text : '1',
      parcelWeight: _weight.text,
      note: _composeNote(),
      item: _itemId.toString(),
      service: _serviceId.toString(),
      districtId: _districtId?.toString(),
      areaId: _areaId?.toString(),
      package: _packageId.toString(),
    );
    if (!ok) return;
    // Show the new order (and updated counts) right away; once more shortly
    // after in case the server was a moment late.
    try {
      await ParcelStore.instance.refreshRecent().timeout(const Duration(seconds: 8));
    } catch (_) {}
    Future.delayed(const Duration(seconds: 3), () => ParcelStore.instance.refreshRecent());
  }

  /// The create API has no quantity / item-description fields, so they are
  /// put in front of the note where the delivery agent will see them.
  String _composeNote() {
    final parts = <String>[];
    if (_qty > 1) parts.add('Qty: $_qty');
    if (_itemDesc.text.trim().isNotEmpty) parts.add('Items: ${_itemDesc.text.trim()}');
    if (_note.text.trim().isNotEmpty) parts.add(_note.text.trim());
    return parts.join(' | ');
  }

  // ---- customer history (from your own parcels) ---------------------------
  Widget _historyBanner() {
    final c = _news.customerInfoData.value; // read first so Obx always listens
    final n = _norm(_phone.text);
    if (_phone.text.trim().length != 11 || n.isEmpty) return const SizedBox.shrink();
    var total = 0, ok = 0, bad = 0;
    for (final p in ParcelStore.instance.items) {
      if (_norm(p.recipientPhone) != n) continue;
      total++;
      final g = DeliveryStatus.groupOf(StatusNames.title(p.status));
      if (g == DeliveryGroup.completed) ok++;
      if (g == DeliveryGroup.returned || g == DeliveryGroup.cancelled) bad++;
    }
    final netRet = int.tryParse('${c.returned}') ?? 0;
    final risky = bad >= 2 || (total >= 2 && bad / total >= 0.5) || netRet >= 3;
    if (total == 0 && !risky) return const SizedBox.shrink();
    final color = risky ? AppTokens.danger : AppTokens.textMuted;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: risky ? AppTokens.dangerSoft : AppTokens.bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: risky ? AppTokens.danger : AppTokens.border),
      ),
      child: Row(children: [
        Icon(risky ? Icons.warning_amber_rounded : Icons.history, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            risky
                ? 'Risky customer. Your history: $total parcels, $ok delivered, $bad returned/cancelled.'
                    '${netRet >= 3 ? ' Returned $netRet times across Parcelo.' : ''} Consider confirming by phone first.'
                : 'Your history with this number: $total parcels, $ok delivered, $bad returned/cancelled.',
            style: TextStyle(color: risky ? AppTokens.danger : AppTokens.text, fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ]),
    );
  }

  // ---- templates ----------------------------------------------------------
  void _applyTemplate(OrderTemplate t) {
    final f = t.fields;
    setState(() {
      _name.text = f['name'] ?? '';
      _phone.text = f['phone'] ?? '';
      _address.text = f['address'] ?? '';
      _cod.text = f['cod'] ?? '';
      if ((f['weight'] ?? '').isNotEmpty) _weight.text = f['weight']!;
      _itemDesc.text = f['items'] ?? '';
      _note.text = f['note'] ?? '';
    });
    if (_phone.text.length == 11) _news.getCustomerData(number: _phone.text);
  }

  Future<void> _templates() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => StatefulBuilder(builder: (c, setSheet) {
        final list = OrderTemplates.all();
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(c).size.height * 0.75),
            child: ListView(shrinkWrap: true, children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: Text('Order templates', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              ),
              ListTile(
                leading: const Icon(Icons.add_circle_outline, color: AppTokens.primary),
                title: const Text('Save this order as a template'),
                onTap: () async {
                  final name = await _askName();
                  if (name == null || name.trim().isEmpty) return;
                  OrderTemplates.save(OrderTemplate(name.trim(), {
                    'name': _name.text.trim(),
                    'phone': _phone.text.trim(),
                    'address': _address.text.trim(),
                    'cod': _cod.text.trim(),
                    'weight': _weight.text.trim(),
                    'items': _itemDesc.text.trim(),
                    'note': _note.text.trim(),
                  }));
                  setSheet(() {});
                },
              ),
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('No templates yet. Fill the form, then save it here for next time.',
                      style: TextStyle(color: AppTokens.textMuted)),
                ),
              for (final t in list)
                ListTile(
                  leading: const Icon(Icons.bookmark_outline),
                  title: Text(t.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                      [t.fields['name'], t.fields['phone'], if ((t.fields['cod'] ?? '').isNotEmpty) '৳${t.fields['cod']}']
                          .where((e) => (e ?? '').isNotEmpty)
                          .join('  •  '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppTokens.danger),
                    onPressed: () {
                      OrderTemplates.remove(t.name);
                      setSheet(() {});
                    },
                  ),
                  onTap: () {
                    Navigator.pop(c);
                    _applyTemplate(t);
                  },
                ),
            ]),
          ),
        );
      }),
    );
  }

  Future<String?> _askName() {
    final ctl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Template name'),
        content: TextField(controller: ctl, autofocus: true, decoration: const InputDecoration(hintText: 'e.g. Rahim - Mirpur')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, ctl.text), child: const Text('Save')),
        ],
      ),
    );
  }

  Future<void> _quickFill() async {
    final ctl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Quick fill from message'),
        content: TextField(
          controller: ctl,
          maxLines: 6,
          decoration: const InputDecoration(
              hintText: 'Paste the customer message: name, phone, address, amount'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, ctl.text), child: const Text('Fill')),
        ],
      ),
    );
    if (text == null || text.trim().isEmpty) return;
    final r = MessageParser.parse(text);
    setState(() {
      if (r.name != null) _name.text = r.name!;
      if (r.phone != null) {
        _phone.text = r.phone!;
        _news.getCustomerData(number: r.phone!);
      }
      if (r.address != null) _address.text = r.address!;
      if (r.amount != null) _cod.text = r.amount!;
    });
    _scheduleCharge();
    Get.snackbar('Filled', 'Please check every field before saving.',
        snackPosition: SnackPosition.BOTTOM);
  }

  // ---- UI ----------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.light(),
      child: Scaffold(
        appBar: AppBar(title: Text(I18n.tr('Create new order'))),
        body: _loadingOptions
            ? const Center(child: CircularProgressIndicator())
            : _optionsError != null
                ? Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(_optionsError!),
                      const SizedBox(height: 8),
                      OutlinedButton(onPressed: _loadOptions, child: const Text('Retry')),
                    ]),
                  )
                : Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.all(AppTokens.gap),
                      children: [
                        Row(children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _quickFill,
                              icon: const Icon(Icons.auto_fix_high),
                              label: const Text('Quick fill'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _templates,
                              icon: const Icon(Icons.bookmarks_outlined),
                              label: const Text('Templates'),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        _section(I18n.tr('Delivery details'), [
                          _label('Delivery service'),
                          _dropdown(_services, _serviceId, (v) {
                            setState(() => _serviceId = v);
                            _scheduleCharge();
                          }),
                          const SizedBox(height: 12),
                          _label('Item type'),
                          _dropdown(_items, _itemId, (v) {
                            final it = _items.firstWhere((e) => DataParser.toInt(e['id']) == v);
                            setState(() {
                              _itemId = v;
                              _itemCharge = DataParser.toInt(it['charge']) ?? 0;
                            });
                            _scheduleCharge();
                          }),
                          const SizedBox(height: 12),
                          _label('Merchant order ID (optional)'),
                          TextFormField(
                            controller: _merchantOrderId,
                            decoration: const InputDecoration(hintText: 'Your own order / invoice number'),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        _section(I18n.tr('Recipient'), [
                          _label('Phone'),
                          TextFormField(
                            controller: _phone,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: const InputDecoration(hintText: '01XXXXXXXXX'),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Enter the phone number';
                              if (v.length != 11) return 'Phone number must be 11 digits';
                              return null;
                            },
                            onChanged: (v) {
                              setState(() {}); // refresh the history banner
                              if (v.trim().length == 11) {
                                _news.getCustomerData(number: v);
                              } else {
                                _news.customerInfoData.value = QuickTechCustomerInfoModel();
                              }
                            },
                          ),
                          Obx(() {
                            final c = _news.customerInfoData.value;
                            if (c.delivered == null) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(children: [
                                StatusChip('Delivered ${c.delivered}', tone: ChipTone.success),
                                const SizedBox(width: 8),
                                StatusChip('Returned ${c.returned}', tone: ChipTone.danger),
                              ]),
                            );
                          }),
                          Obx(() => _historyBanner()),
                          const SizedBox(height: 12),
                          _label('Name'),
                          TextFormField(
                            controller: _name,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(hintText: 'Recipient name'),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter the name' : null,
                          ),
                          const SizedBox(height: 12),
                          _label('Address'),
                          TextFormField(
                            controller: _address,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              hintText: 'Full address, or paste: name, phone, district, thana',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter the address' : null,
                          ),
                          const SizedBox(height: 12),
                          _areaBlock(),
                        ]),
                        const SizedBox(height: 12),
                        _section(I18n.tr('Parcel'), [
                          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                _label('Weight (kg)'),
                                TextFormField(
                                  controller: _weight,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                  decoration: const InputDecoration(hintText: 'e.g. 1'),
                                  onChanged: (_) => _scheduleCharge(),
                                  validator: (v) => (v == null || v.isEmpty) ? 'Enter weight' : null,
                                ),
                              ]),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                _label('Lot no. (optional)'),
                                TextFormField(
                                  controller: _lot,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                  decoration: const InputDecoration(hintText: '1'),
                                ),
                              ]),
                            ),
                          ]),
                          const SizedBox(height: 12),
                          _label('Item description (optional)'),
                          TextFormField(
                            controller: _itemDesc,
                            decoration: const InputDecoration(hintText: 'Item names and prices'),
                          ),
                          const SizedBox(height: 12),
                          _label('Quantity'),
                          Row(children: [
                            IconButton.outlined(
                              onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                              icon: const Icon(Icons.remove),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 18),
                              child: Text('$_qty', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                            ),
                            IconButton.outlined(
                              onPressed: () => setState(() => _qty++),
                              icon: const Icon(Icons.add),
                            ),
                          ]),
                          const SizedBox(height: 12),
                          _label('Amount to collect (৳)'),
                          TextFormField(
                            controller: _cod,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            decoration: const InputDecoration(hintText: 'Including delivery charge'),
                            onChanged: (_) => _scheduleCharge(),
                            validator: (v) => (v == null || v.isEmpty) ? 'Enter the amount' : null,
                          ),
                          const SizedBox(height: 12),
                          _label('Special instructions (optional)'),
                          TextFormField(
                            controller: _note,
                            maxLines: 3,
                            decoration: const InputDecoration(hintText: 'Note for the delivery agent'),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        _costCard(),
                        const SizedBox(height: 16),
                        Row(children: [
                          Expanded(child: ElevatedButton(onPressed: _submit, child: Text(I18n.tr('Save order')))),
                          const SizedBox(width: 12),
                          Expanded(child: OutlinedButton(onPressed: () => Get.back(), child: Text(I18n.tr('Cancel')))),
                        ]),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ...children,
        ]),
      );

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t, style: const TextStyle(color: AppTokens.textMuted, fontWeight: FontWeight.w600)),
      );

  Widget _dropdown(List<dynamic> list, int? value, ValueChanged<int?> onChanged,
      {String hint = 'Select', bool required = false}) {
    return DropdownButtonFormField<int>(
      key: ValueKey('dd-$hint-$value'),
      initialValue: value,
      isExpanded: true,
      hint: Text(hint),
      decoration: const InputDecoration(),
      validator: (v) => (v == null) ? 'Please select' : null,
      onChanged: onChanged,
      items: list
          .map<DropdownMenuItem<int>>((e) => DropdownMenuItem<int>(
                value: DataParser.toInt(e['id']),
                child: Text(e['title'].toString()),
              ))
          .toList(),
    );
  }

  Widget _search({
    required Key key,
    required String hint,
    required String? selected,
    required Future<List<String>> Function() source,
    required ValueChanged<String?> onPick,
  }) {
    return DropdownSearch<String>(
      key: key,
      selectedItem: selected,
      items: (filter, _) async {
        final all = await source();
        if (filter.isEmpty) return all;
        return all.where((n) => n.toLowerCase().contains(filter.toLowerCase())).toList();
      },
      onChanged: onPick,
      popupProps: const PopupProps.menu(showSearchBox: true),
      decoratorProps: DropDownDecoratorProps(decoration: InputDecoration(hintText: hint)),
    );
  }

  Widget _costCard() {
    final cod = double.tryParse(_cod.text) ?? 0;
    final del = (_charge?.deliveryCharge ?? 0).toDouble();
    final codFee = (_charge?.codCharge ?? 0).toDouble();
    String f(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);
    Widget row(String l, String v, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Expanded(child: Text(l, style: TextStyle(color: bold ? AppTokens.text : AppTokens.textMuted, fontWeight: bold ? FontWeight.w800 : FontWeight.w500))),
            Text(_calculating ? '...' : v, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600, fontSize: bold ? 18 : 15)),
          ]),
        );
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(I18n.tr('Cost of delivery'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        row('Amount to collect', '৳${f(cod)}'),
        row('Delivery fee', '৳${f(del)}'),
        row('COD fee', '৳${f(codFee)}'),
        row('Item charge', '৳$_itemCharge'),
        const Divider(),
        row('You receive', '৳${f(cod - (del + codFee))}', bold: true),
        const SizedBox(height: 6),
        const Text('Orders placed after 5 PM are processed the next day.',
            style: TextStyle(fontSize: 12, color: AppTokens.textMuted)),
      ]),
    );
  }
}

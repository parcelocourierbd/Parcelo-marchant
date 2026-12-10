import '../../../core/dark_mode.dart';
import 'dart:async';
import 'dart:convert';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../../../GlobalUtils/data_parser.dart';
import '../../../Models/charge_model.dart';
import '../../../Network/calculate_services.dart';
import '../../Parcel/services/districts_service.dart';
import 'package:get/get.dart';
import 'package:percelo_merchant/Network/MerchantNetwork.dart';

import '../../../design/app_theme.dart';
import '../../../design/widgets.dart';
import '../widget/html_view.dart';
import 'controller/pricing_controller.dart';

class PricingPage extends StatelessWidget {
  final PricingController pricingController = Get.put(PricingController());

  PricingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppTokens.bg,
        appBar: AppBar(
          backgroundColor: AppTokens.primary,
          foregroundColor: Colors.white,
          title: const Text('Pricing', style: TextStyle(fontWeight: FontWeight.w700)),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [Tab(text: 'Calculator'), Tab(text: 'Rate plans')],
          ),
        ),
        body: TabBarView(children: [const _ChargeCalculator(), _plans()]),
      ),
    );
  }

  Widget _plans() {
    return Obx(() {
      if (pricingController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (pricingController.pricesList.isEmpty) {
        return const EmptyState(icon: Icons.sell_outlined, message: 'No rate plans published yet. Use the Calculator tab.');
      }
      return ListView.separated(
        padding: const EdgeInsets.all(AppTokens.gap),
        itemCount: pricingController.pricesList.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final item = pricingController.pricesList[i];
          return _plan(title: item.name, price: item.price, text: item.text, image: item.image);
        },
      );
    });
  }

  Widget _plan({String? title, String? price, String? text, String? image}) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (image != null && image.isNotEmpty)
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTokens.radius)),
            child: DarkSafe(
              child: Image.network(
                '${MerchantNetwork.rootUrl}$image',
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(title ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              if (price != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTokens.primarySoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('৳ $price',
                      style: const TextStyle(
                          color: AppTokens.primaryDark, fontWeight: FontWeight.w800, fontSize: 16)),
                ),
            ]),
            if (text != null && text.isNotEmpty) ...[
              const SizedBox(height: 8),
              HTMLView(htmlData: text),
            ],
          ]),
        ),
      ]),
    );
  }
}


class _Dest {
  final int districtId;
  final String name;
  final int packageId;
  final String zone;
  _Dest(this.districtId, this.name, this.packageId, this.zone);
  String get label => '$name  ·  $zone';
  @override
  bool operator ==(Object o) => o is _Dest && o.districtId == districtId;
  @override
  int get hashCode => districtId;
}

/// Delivery charge calculator. Same endpoints as the create-order screen:
///   GET  api/merchant/delivery-items
///   GET  api/merchant/get_district_by_package_id/{package}
///   POST api/merchant/delivery-charge/calculate
class _ChargeCalculator extends StatefulWidget {
  const _ChargeCalculator();

  @override
  State<_ChargeCalculator> createState() => _ChargeCalculatorState();
}

class _ChargeCalculatorState extends State<_ChargeCalculator> {
  List<dynamic> _services = [];
  List<dynamic> _items = [];
  List<_Dest> _dests = [];
  int? _serviceId;
  int? _itemId;
  int _itemCharge = 0;
  _Dest? _dest;
  final _weight = TextEditingController(text: '1');
  final _cod = TextEditingController();
  bool _loading = true;
  String? _error;
  bool _calculating = false;
  bool _calcFailed = false;
  ChargeCalculateModel? _charge;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _weight.dispose();
    _cod.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await http.get(Uri.parse('${MerchantNetwork.rootUrl}api/merchant/delivery-items'));
      if (r.statusCode != 200) throw Exception('status ${r.statusCode}');
      final data = json.decode(r.body) as Map<String, dynamic>;
      final services = (data['services'] ?? []) as List;
      final items = (data['items'] ?? []) as List;
      final packages = (data['packages'] ?? []) as List;
      // Every zone has its own districts, so the zone follows the district.
      final lists = await Future.wait(packages.map((pk) async {
        final id = DataParser.toInt(pk['id']);
        if (id == null) return <_Dest>[];
        try {
          final m = await DistrictsService().fetchDistricts(divisionId: id, isFromRegister: false);
          return [
            for (final d in m.districtList ?? [])
              if (d.id != null) _Dest(d.id!, (d.name ?? '').toString(), id, (pk['title'] ?? '').toString()),
          ];
        } catch (_) {
          return <_Dest>[];
        }
      }));
      final seen = <int>{};
      final all = <_Dest>[
        for (final l in lists)
          for (final d in l)
            if (seen.add(d.districtId)) d,
      ]..sort((a, b) => a.name.compareTo(b.name));
      if (!mounted) return;
      setState(() {
        _services = services;
        _items = items;
        _dests = all;
        if (services.isNotEmpty) _serviceId = DataParser.toInt(services[0]['id']);
        if (items.isNotEmpty) {
          _itemId = DataParser.toInt(items[0]['id']);
          _itemCharge = DataParser.toInt(items[0]['charge']) ?? 0;
        }
        _loading = false;
        if (all.isEmpty) _error = 'No delivery areas found.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load delivery options. Check your connection.';
      });
    }
  }

  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), _calc);
  }

  Future<void> _calc() async {
    if (_serviceId == null || _itemId == null || _dest == null) {
      if (mounted) setState(() => _charge = null);
      return;
    }
    setState(() {
      _calculating = true;
      _calcFailed = false;
    });
    try {
      final res = await costCalculateService(
        service: _serviceId.toString(),
        packId: _dest!.packageId.toString(),
        cod: _cod.text.trim().isEmpty ? '0' : _cod.text.trim(),
        weightId: _weight.text.trim().isEmpty ? '0' : _weight.text.trim(),
        item: _itemId.toString(),
      );
      if (mounted) setState(() => _charge = res);
    } catch (_) {
      if (mounted) setState(() => _calcFailed = true);
    } finally {
      if (mounted) setState(() => _calculating = false);
    }
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600, color: AppTokens.textMuted)),
      );

  Widget _pick(List<dynamic> list, int? value, ValueChanged<int?> onChanged) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      isExpanded: true,
      items: [
        for (final e in list)
          DropdownMenuItem(value: DataParser.toInt(e['id']), child: Text(e['title'].toString(), overflow: TextOverflow.ellipsis)),
      ],
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_error!, style: const TextStyle(color: AppTokens.danger)),
          TextButton(onPressed: _load, child: const Text('Retry')),
        ]),
      );
    }
    return ListView(padding: const EdgeInsets.all(AppTokens.gap), children: [
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppTokens.primarySoft, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.calculate_rounded, color: AppTokens.primary),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Delivery charge calculator',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            ),
          ]),
          const SizedBox(height: 14),
          _label('From'),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                color: AppTokens.bg, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppTokens.border)),
            child: const Row(children: [
              Icon(Icons.storefront_outlined, size: 18, color: AppTokens.textMuted),
              SizedBox(width: 8),
              Expanded(child: Text('Your pickup address (as saved in Profile)')),
            ]),
          ),
          const SizedBox(height: 12),
          _label('To (district)'),
          DropdownSearch<_Dest>(
            selectedItem: _dest,
            items: (filter, _) => filter.isEmpty
                ? _dests
                : _dests.where((d) => d.name.toLowerCase().contains(filter.toLowerCase())).toList(),
            itemAsString: (d) => d.label,
            compareFn: (a, b) => a == b,
            popupProps: const PopupProps.menu(showSearchBox: true),
            decoratorProps: const DropDownDecoratorProps(
              decoration: InputDecoration(hintText: 'Search and pick a district'),
            ),
            onChanged: (d) {
              setState(() => _dest = d);
              _schedule();
            },
          ),
          const SizedBox(height: 12),
          _label('Delivery service'),
          _pick(_services, _serviceId, (v) {
            setState(() => _serviceId = v);
            _schedule();
          }),
          const SizedBox(height: 12),
          _label('Item type'),
          _pick(_items, _itemId, (v) {
            final it = _items.firstWhere((e) => DataParser.toInt(e['id']) == v);
            setState(() {
              _itemId = v;
              _itemCharge = DataParser.toInt(it['charge']) ?? 0;
            });
            _schedule();
          }),
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _label('Weight (kg)'),
                TextField(
                  controller: _weight,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(hintText: 'e.g. 1'),
                  onChanged: (_) => _schedule(),
                ),
              ]),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _label('Amount to collect (COD)'),
                TextField(
                  controller: _cod,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(hintText: '0', prefixText: '৳ '),
                  onChanged: (_) => _schedule(),
                ),
              ]),
            ),
          ]),
        ]),
      ),
      const SizedBox(height: 14),
      _result(),
    ]);
  }

  Widget _result() {
    if (_dest == null) {
      return const EmptyState(icon: Icons.touch_app_outlined, message: 'Pick a district to see the delivery charge');
    }
    if (_calcFailed) {
      return AppCard(
        child: Column(children: [
          const Text('Could not calculate the charge.', style: TextStyle(color: AppTokens.danger)),
          TextButton(onPressed: _calc, child: const Text('Try again')),
        ]),
      );
    }
    final cod = double.tryParse(_cod.text) ?? 0;
    final del = (_charge?.deliveryCharge ?? 0).toDouble();
    final codFee = (_charge?.codCharge ?? 0).toDouble();
    String f(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);
    Widget row(String l, String v, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Expanded(
                child: Text(l,
                    style: TextStyle(
                        color: bold ? AppTokens.text : AppTokens.textMuted,
                        fontWeight: bold ? FontWeight.w800 : FontWeight.w500))),
            Text(_calculating ? '...' : v,
                style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600, fontSize: bold ? 18 : 15)),
          ]),
        );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppTokens.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius),
        border: Border.all(color: AppTokens.border),
      ),
      child: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
                colors: [AppTokens.primaryDark, AppTokens.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('To ${_dest!.name} · ${_dest!.zone}',
                style: const TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 4),
            const Text('Delivery charge', style: TextStyle(color: Colors.white70)),
            Text(_calculating ? '...' : '৳${f(del)}',
                style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            row('Delivery fee', '৳${f(del)}'),
            row('COD fee', '৳${f(codFee)}'),
            row('Total charges', '৳${f(del + codFee)}'),
            row('Item charge', '৳$_itemCharge'),
            if (cod > 0) ...[
              const Divider(),
              row('Amount to collect', '৳${f(cod)}'),
              row('You receive', '৳${f(cod - (del + codFee))}', bold: true),
            ],
            const SizedBox(height: 6),
            const Text('Charges are calculated by the server with your account rates.',
                style: TextStyle(fontSize: 12, color: AppTokens.textMuted)),
          ]),
        ),
      ]),
    );
  }
}

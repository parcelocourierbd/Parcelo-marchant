import 'dart:convert';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../../GlobalUtils/data_parser.dart';
import '../../Network/MerchantNetwork.dart';
import '../../core/parcel_store.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';
import 'model/track_model.dart';
import 'models/get_area_model.dart';
import 'services/districts_service.dart';
import 'services/get_are_service.dart';
import 'services/track_parcel_service.dart';

class _Dist {
  final int id;
  final String name;
  _Dist(this.id, this.name);
  @override
  bool operator ==(Object o) => o is _Dist && o.id == id;
  @override
  int get hashCode => id;
}

/// Edit everything about a parcel's recipient: name, phones, address,
/// district, thana (area), COD and note.
///
/// The server endpoint (POST api/merchant/parcelnoteupdate) was built for
/// phone + note only. This screen sends all fields and then READS THE PARCEL
/// BACK to see what the server really saved, and tells you which fields it
/// ignored, so it never claims a change that did not happen.
// ignore: camel_case_types
class QuickTechIT_EditParcel extends StatefulWidget {
  const QuickTechIT_EditParcel({super.key});

  @override
  State<QuickTechIT_EditParcel> createState() => _EditState();
}

class _EditState extends State<QuickTechIT_EditParcel> {
  late final String _code = Get.parameters['id'] ?? '';
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _cod = TextEditingController();
  final _note = TextEditingController();

  Parcel? _p;
  List<_Dist> _districts = [];
  List<AreaList> _areas = [];
  _Dist? _dist;
  AreaList? _area;
  bool _loading = true;
  bool _saving = false;
  bool _areasLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _address, _cod, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await Future.wait([TrackParcelService().getData(_code), _loadDistricts()]);
      final p = (res[0] as TrackModel).parcel;
      if (p == null) throw Exception('no parcel');
      _p = p;
      _name.text = p.recipientName ?? '';
      _phone.text = (p.recipientPhone ?? '').replaceAll(RegExp(r'[^0-9]'), '');
      _address.text = p.recipientAddress ?? '';
      final cod = num.tryParse(p.cod ?? '');
      _cod.text = cod == null ? '' : cod.round().toString();
      _note.text = p.note ?? '';
      final did = int.tryParse(p.upDistrictId ?? '');
      _dist = _districts.firstWhereOrNull((d) => d.id == did);
      if (_dist != null) await _loadAreas(_dist!.id, select: int.tryParse(p.areaId ?? ''));
      if (!mounted) return;
      setState(() => _loading = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load this parcel.';
      });
    }
  }

  Future<void> _loadDistricts() async {
    final r = await http.get(Uri.parse('${MerchantNetwork.rootUrl}api/merchant/delivery-items'));
    final packages = (json.decode(r.body)['packages'] ?? []) as List;
    final lists = await Future.wait(packages.map((pk) async {
      final id = DataParser.toInt(pk['id']);
      if (id == null) return <_Dist>[];
      try {
        final m = await DistrictsService().fetchDistricts(divisionId: id, isFromRegister: false);
        return [
          for (final d in m.districtList ?? [])
            if (d.id != null) _Dist(d.id!, (d.name ?? '').toString()),
        ];
      } catch (_) {
        return <_Dist>[];
      }
    }));
    final seen = <int>{};
    _districts = [
      for (final l in lists)
        for (final d in l)
          if (seen.add(d.id)) d,
    ]..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<void> _loadAreas(int districtId, {int? select}) async {
    setState(() => _areasLoading = true);
    try {
      final m = await GetAreaService().fetchGetArea(districtId: districtId);
      _areas = m.areaList ?? [];
      _area = select == null ? null : _areas.firstWhereOrNull((a) => a.id == select);
    } catch (_) {
      _areas = [];
      _area = null;
    }
    if (mounted) setState(() => _areasLoading = false);
  }

  String _norm(String? s) => (s ?? '').trim();

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _p == null) return;
    setState(() => _saving = true);
    final id = GetStorage().read('storageUser').toString();
    try {
      final body = <String, String>{
        'parcel_id': '${_p!.id}',
        'recipientName': _name.text.trim(),
        'recipientPhone': _phone.text.trim(),
        'recipientAddress': _address.text.trim(),
        'cod': _cod.text.trim(),
        'note': _note.text.trim(),
        if (_dist != null) 'district_id': '${_dist!.id}',
        if (_area != null) 'area_id': '${_area!.id}',
      };
      Future<http.Response> send(Map<String, String> b) => http.post(
            Uri.parse('${MerchantNetwork.rootUrl}api/merchant/parcelnoteupdate'),
            headers: {'id': id, 'Accept': 'application/json'},
            body: b,
          ).timeout(const Duration(seconds: 25));
      var r = await send(body);
      if (r.statusCode >= 400) {
        // The server may refuse unknown fields: retry with what it always accepted.
        final basic = {
          'parcel_id': body['parcel_id']!,
          'recipientPhone': body['recipientPhone']!,
          'note': body['note']!,
        };
        final r2 = await send(basic);
        if (r2.statusCode >= 400) {
          var msg = r.body;
          try {
            final j = json.decode(r.body);
            if (j is Map && j['message'] != null) msg = j['message'].toString();
          } catch (_) {}
          if (msg.length > 160) msg = msg.substring(0, 160);
          throw Exception('Server said ${r.statusCode}: $msg');
        }
        r = r2;
      }

      // Read it back: what did the server really keep?
      final fresh = (await TrackParcelService().getData(_code)).parcel;
      final notSaved = <String>[];
      void check(String label, String want, String? got) {
        if (_norm(want) != _norm(got)) notSaved.add(label);
      }

      if (fresh != null) {
        check('Name', _name.text, fresh.recipientName);
        check('Phone', _phone.text, fresh.recipientPhone);
        check('Address', _address.text, fresh.recipientAddress);
        check('Note', _note.text, fresh.note);
        final oldCod = num.tryParse(_p!.cod ?? '');
        final newCod = num.tryParse(_cod.text.trim());
        final gotCod = num.tryParse(fresh.cod ?? '');
        if (newCod != null && newCod != gotCod) notSaved.add('COD');
        if (_dist != null && '${_dist!.id}' != fresh.upDistrictId) notSaved.add('District');
        if (_area != null && '${_area!.id}' != fresh.areaId) notSaved.add('Thana');
        // oldCod only used to tell "unchanged" from "ignored"
        notSaved.removeWhere((l) => l == 'COD' && newCod == oldCod);
      }
      ParcelStore.instance.refreshRecent();
      if (!mounted) return;
      setState(() => _saving = false);
      if (notSaved.isEmpty) {
        Get.snackbar('Saved', 'Parcel updated', snackPosition: SnackPosition.BOTTOM, duration: const Duration(seconds: 2));
        Get.back();
      } else {
        await showDialog<void>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('Partly saved'),
            content: Text('The server did not accept these changes yet: ${notSaved.join(', ')}.\n\n'
                'The rest was saved. Ask support to change the others, or ask your developer to allow them on the server.'),
            actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
          ),
        );
        if (mounted) Get.back();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      final why = e.toString().replaceFirst('Exception: ', '');
      Get.snackbar('Error', 'Could not update the parcel. $why',
          snackPosition: SnackPosition.BOTTOM, backgroundColor: AppTokens.danger, colorText: Colors.white);
    }
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600, color: AppTokens.textMuted)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.bg,
      appBar: AppBar(
        backgroundColor: AppTokens.bg,
        foregroundColor: AppTokens.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text('Edit parcel', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!),
                    TextButton(onPressed: _load, child: const Text('Retry')),
                  ]),
                )
              : Form(
                  key: _formKey,
                  child: ListView(padding: const EdgeInsets.fromLTRB(AppTokens.gap, 4, AppTokens.gap, 24), children: [
                    AppCard(
                      child: Row(children: [
                        const Icon(Icons.confirmation_number_outlined, color: AppTokens.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text('CN# ${_p?.trackingCode ?? _code}',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    _section('Recipient', [
                      _label('Name'),
                      TextFormField(
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        validator: (v) => (v ?? '').trim().isEmpty ? 'Enter the name' : null,
                      ),
                      const SizedBox(height: 12),
                      _label('Phone'),
                      TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (v) => (v ?? '').length != 11 ? 'Phone number must be 11 digits' : null,
                      ),
                    ]),
                    const SizedBox(height: 12),
                    _section('Delivery address', [
                      _label('Address'),
                      TextFormField(
                        controller: _address,
                        maxLines: 3,
                        validator: (v) => (v ?? '').trim().isEmpty ? 'Enter the address' : null,
                      ),
                      const SizedBox(height: 12),
                      _label('District'),
                      DropdownSearch<_Dist>(
                        selectedItem: _dist,
                        items: (f, _) => f.isEmpty
                            ? _districts
                            : _districts.where((d) => d.name.toLowerCase().contains(f.toLowerCase())).toList(),
                        itemAsString: (d) => d.name,
                        compareFn: (a, b) => a == b,
                        popupProps: const PopupProps.menu(showSearchBox: true),
                        decoratorProps: const DropDownDecoratorProps(decoration: InputDecoration(hintText: 'Choose district')),
                        onChanged: (d) {
                          setState(() {
                            _dist = d;
                            _area = null;
                            _areas = [];
                          });
                          if (d != null) _loadAreas(d.id);
                        },
                      ),
                      const SizedBox(height: 12),
                      _label('Thana / area'),
                      _areasLoading
                          ? const LinearProgressIndicator()
                          : DropdownSearch<AreaList>(
                              selectedItem: _area,
                              items: (f, _) => f.isEmpty
                                  ? _areas
                                  : _areas.where((a) => (a.name ?? '').toLowerCase().contains(f.toLowerCase())).toList(),
                              itemAsString: (a) => a.name ?? '',
                              compareFn: (a, b) => a.id == b.id,
                              enabled: _dist != null,
                              popupProps: const PopupProps.menu(showSearchBox: true),
                              decoratorProps: DropDownDecoratorProps(
                                  decoration: InputDecoration(hintText: _dist == null ? 'Choose a district first' : 'Choose thana')),
                              onChanged: (a) => setState(() => _area = a),
                            ),
                    ]),
                    const SizedBox(height: 12),
                    _section('Parcel', [
                      _label('Amount to collect (COD)'),
                      TextFormField(
                        controller: _cod,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(prefixText: '৳ '),
                      ),
                      const SizedBox(height: 12),
                      _label('Note'),
                      TextFormField(controller: _note, maxLines: 3),
                    ]),
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Save changes'),
                    ),
                  ]),
                ),
    );
  }

  Widget _section(String title, List<Widget> children) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          ...children,
        ]),
      );
}

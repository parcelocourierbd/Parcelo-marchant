import '../../core/app_lock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../Models/MerchantModel.dart';
import '../../Models/NearestZoneModel.dart';
import '../../Network/MerchantNetwork.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';
import 'profile_repo.dart';

/// One page for the old Profile + Settings screens:
/// header, verification badge, Personal/Business tabs and payment info.
/// Reads GET api/merchant/profile, saves through api/merchant/profile/update.
class ProfileScreen extends StatefulWidget {
  final int initialTab;
  /// Opens only the payment details (menu: Payment Info).
  final bool paymentOnly;
  const ProfileScreen({super.key, this.initialTab = 0, this.paymentOnly = false});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  MerchantModel? _u;
  List<NearestZoneModel> _zones = [];
  late int _tab = widget.initialTab;
  bool _loading = true;
  bool _failed = false;
  bool _saving = false;

  static const _methods = ['Bank', 'bKash', 'Rocket', 'Nagad'];
  static const _pickupModes = ['As Per Request', 'Daily'];
  static const _withdrawals = ['As Per Request', 'Daily', 'Weekly'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final net = MerchantNetwork();
      final r = await Future.wait([net.getUserData(), net.getNearestZones().catchError((_) => <NearestZoneModel>[])]);
      if (!mounted) return;
      setState(() {
        _u = r[0] as MerchantModel;
        _zones = r[1] as List<NearestZoneModel>;
        _loading = false;
        _failed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = _u == null;
      });
    }
  }

  // ---- helpers -------------------------------------------------------------
  String _s(dynamic v) => (v == null || v.toString() == 'null') ? '' : v.toString().trim();

  String _phone(dynamic v) {
    final s = _s(v);
    if (s.isEmpty) return '';
    return s.startsWith('0') || s.startsWith('+') ? s : '0$s';
  }

  int _int(dynamic v, int dflt) => int.tryParse(_s(v)) ?? dflt;

  String get _zoneName {
    final id = _s(_u?.nearestZone);
    for (final z in _zones) {
      if (_s(z.id) == id) return _s(z.zonename);
    }
    return '';
  }

  void _copy(String text, String what) {
    if (text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$what copied')));
  }

  /// Every field the update API knows, taken from the current profile, so a
  /// single-field edit never blanks the others (the old page sent them all).
  Map<String, String> _current() {
    final u = _u!;
    return {
      'phoneNumber': _s(u.phoneNumber),
      'pickLocation': _s(u.pickLocation),
      'pickupPreference': '${_int(u.pickupPreference, 1)}',
      'paymentMethod': '${_int(u.paymentMethod, 1)}',
      'withdrawal': '${_int(u.withdrawal, 1)}',
      'nameOfBank': _s(u.nameOfBank),
      'bankBranch': _s(u.bankBranch),
      'bankAcHolder': _s(u.bankAcHolder),
      'bankAcNo': _s(u.bankAcNo),
      'bkashNumber': _phone(u.bkashNumber),
      'rocketNumber': _phone(u.roketNumber),
      'nogodNumber': _phone(u.nogodNumber),
      'pickupDistrict': _s(u.nearestZone),
    };
  }

  Future<bool> _save(Map<String, String> changes) async {
    if (_u == null) return false;
    setState(() => _saving = true);
    final res = await ProfileRepo.update({..._current(), ...changes});
    if (!mounted) return res.ok;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
    if (res.ok) await _load();
    return res.ok;
  }

  // ---- bottom sheets ---------------------------------------------------------
  Future<void> _sheet(String title, List<Widget> body, Future<bool> Function() onSave) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(c).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            ...body,
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (await onSave() && c.mounted) Navigator.pop(c);
                },
                child: const Text('Save'),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label,
          {TextInputType? type, int maxLines = 1, List<TextInputFormatter>? fmt}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: c,
          keyboardType: type,
          maxLines: maxLines,
          inputFormatters: fmt,
          decoration: InputDecoration(labelText: label),
        ),
      );

  void _editPhone() {
    final c = TextEditingController(text: _phone(_u!.phoneNumber));
    _sheet('Primary contact number', [
      _field(c, 'Mobile number', type: TextInputType.phone),
    ], () {
      final v = c.text.trim();
      if (!RegExp(r'^01\d{9}$').hasMatch(v)) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Enter an 11 digit number starting with 01')));
        return Future.value(false);
      }
      return _save({'phoneNumber': v});
    });
  }

  void _editPickup() {
    final c = TextEditingController(text: _s(_u!.pickLocation));
    int? zone = int.tryParse(_s(_u!.nearestZone));
    if (!_zones.any((z) => _s(z.id) == '$zone')) zone = null;
    _sheet('Pickup address', [
      _field(c, 'Address', type: TextInputType.multiline, maxLines: 3),
      StatefulBuilder(
        builder: (context, set) => DropdownButtonFormField<int>(
          initialValue: zone,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Nearest zone'),
          items: [
            for (final z in _zones)
              DropdownMenuItem(value: int.tryParse(_s(z.id)), child: Text(_s(z.zonename))),
          ],
          onChanged: (v) => set(() => zone = v),
        ),
      ),
    ], () {
      if (c.text.trim().isEmpty) return Future.value(false);
      return _save({
        'pickLocation': c.text.trim(),
        if (zone != null) 'pickupDistrict': '$zone',
      });
    });
  }

  void _chooseDefaultMethod() {
    var sel = _int(_u!.paymentMethod, 1);
    _sheet('Default payment method', [
      StatefulBuilder(
        builder: (context, set) => RadioGroup<int>(
          groupValue: sel,
          onChanged: (v) => set(() => sel = v ?? sel),
          child: Column(children: [
            for (var i = 0; i < _methods.length; i++)
              RadioListTile<int>(value: i + 1, title: Text(_methods[i]), subtitle: Text(_methodNumber(i + 1))),
          ]),
        ),
      ),
    ], () => _save({'paymentMethod': '$sel'}));
  }

  void _editPaymentMethods() {
    final u = _u!;
    final bank = TextEditingController(text: _s(u.nameOfBank));
    final branch = TextEditingController(text: _s(u.bankBranch));
    final holder = TextEditingController(text: _s(u.bankAcHolder));
    final acno = TextEditingController(text: _s(u.bankAcNo));
    final bkash = TextEditingController(text: _phone(u.bkashNumber));
    final rocket = TextEditingController(text: _phone(u.roketNumber));
    final nagad = TextEditingController(text: _phone(u.nogodNumber));
    var wd = _int(u.withdrawal, 1);
    _sheet('Payment methods', [
      const Text('Bank account', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      _field(bank, 'Bank name'),
      _field(branch, 'Branch'),
      _field(holder, 'Account holder'),
      _field(acno, 'Account number', type: TextInputType.number),
      const Text('Mobile wallets', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      _field(bkash, 'bKash number', type: TextInputType.phone),
      _field(rocket, 'Rocket number', type: TextInputType.phone),
      _field(nagad, 'Nagad number', type: TextInputType.phone),
      const Text('Withdrawal', style: TextStyle(fontWeight: FontWeight.w700)),
      StatefulBuilder(
        builder: (context, set) => RadioGroup<int>(
          groupValue: wd,
          onChanged: (v) => set(() => wd = v ?? wd),
          child: Column(children: [
            for (var i = 0; i < _withdrawals.length; i++)
              RadioListTile<int>(value: i + 1, dense: true, title: Text(_withdrawals[i])),
          ]),
        ),
      ),
    ], () => _save({
          'nameOfBank': bank.text,
          'bankBranch': branch.text,
          'bankAcHolder': holder.text,
          'bankAcNo': acno.text,
          'bkashNumber': bkash.text,
          'rocketNumber': rocket.text,
          'nogodNumber': nagad.text,
          'withdrawal': '$wd',
        }));
  }

  String _methodNumber(int m) {
    final u = _u!;
    switch (m) {
      case 1:
        final ac = _s(u.bankAcNo);
        return [_s(u.nameOfBank), ac].where((e) => e.isNotEmpty).join('  ');
      case 2:
        return _phone(u.bkashNumber);
      case 3:
        return _phone(u.roketNumber);
      default:
        return _phone(u.nogodNumber);
    }
  }

  // ---- UI ----------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.bg,
      appBar: AppBar(
        backgroundColor: AppTokens.primary,
        foregroundColor: Colors.white,
        title: Text(widget.paymentOnly ? 'Payment Info' : 'Profile', style: const TextStyle(fontWeight: FontWeight.w700)),
        bottom: _saving
            ? const PreferredSize(
                preferredSize: Size.fromHeight(3),
                child: LinearProgressIndicator(minHeight: 3),
              )
            : null,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _failed
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Text('Could not load your profile.'),
                    TextButton(
                        onPressed: () {
                          setState(() => _loading = true);
                          _load();
                        },
                        child: const Text('Retry')),
                  ]),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppTokens.gap),
                    children: widget.paymentOnly
                        ? [
                            const Padding(
                              padding: EdgeInsets.only(left: 4, bottom: 8),
                              child: Text('How you get paid',
                                  style: TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.w700, color: AppTokens.textMuted)),
                            ),
                            _payment(),
                          ]
                        : [
                      _header(),
                      const SizedBox(height: 12),
                      _verifyCard(),
                      const SizedBox(height: 12),
                      _tabs(),
                      const SizedBox(height: 12),
                      if (_tab == 0) _personal() else _business(),
                      const SizedBox(height: 18),
                      const Padding(
                        padding: EdgeInsets.only(left: 4, bottom: 8),
                        child: Text('Payment info',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTokens.textMuted)),
                      ),
                      _payment(),
                      const SizedBox(height: 18),
                      const Padding(
                        padding: EdgeInsets.only(left: 4, bottom: 8),
                        child: Text('App settings',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTokens.textMuted)),
                      ),
                      _appSettings(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
    );
  }

  Widget _appSettings() {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(children: [
        SwitchListTile(
          secondary: const Icon(Icons.fingerprint),
          title: const Text('App lock', style: TextStyle(fontWeight: FontWeight.w600)),
          subtitle: const Text('Ask for fingerprint, face or phone PIN when opening the app'),
          value: AppLock.enabled,
          onChanged: (v) async {
            final ok = await AppLock.setEnabled(v);
            if (!ok && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Could not turn it on. Set a screen lock (PIN, pattern or fingerprint) in your phone settings first.')));
            }
            if (mounted) setState(() {});
          },
        ),
      ]),
    );
  }

  Widget _header() {
    final u = _u!;
    final name = _s(u.companyName).isNotEmpty ? _s(u.companyName) : _s(u.firstName);
    final uid = _s(u.username).isNotEmpty ? _s(u.username) : _s(u.id);
    final logo = _s(u.logo);
    return AppCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(children: [
          CircleAvatar(
            radius: 46,
            backgroundColor: AppTokens.bg,
            backgroundImage: logo.isEmpty ? null : NetworkImage('${MerchantNetwork.rootUrl}$logo'),
            onBackgroundImageError: logo.isEmpty ? null : (_, __) {},
            child: logo.isEmpty ? const Icon(Icons.person, size: 54, color: AppTokens.textMuted) : null,
          ),
          const SizedBox(height: 10),
          Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const StatusChip('★ Main profile', tone: ChipTone.success),
          const SizedBox(height: 8),
          Row(mainAxisSize: MainAxisSize.min, children: [
            Text('User ID: $uid', style: const TextStyle(color: AppTokens.textMuted)),
            const SizedBox(width: 6),
            InkWell(
              onTap: () => _copy(uid, 'User ID'),
              child: const Padding(
                  padding: EdgeInsets.all(4), child: Icon(Icons.copy, size: 18, color: AppTokens.primary)),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _verifyCard() {
    final v = _s(_u!.verify).toLowerCase();
    final verified = v == '1' || v == 'true' || v == 'verified';
    return AppCard(
      child: Row(children: [
        const CircleAvatar(
          radius: 24,
          backgroundColor: AppTokens.primarySoft,
          child: Icon(Icons.verified_user_outlined, color: AppTokens.primary),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Ownership verification', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            SizedBox(height: 2),
            Text('Identity & NID details', style: TextStyle(color: AppTokens.textMuted, fontSize: 13)),
          ]),
        ),
        StatusChip(verified ? 'Verified' : 'Unverified', tone: verified ? ChipTone.success : ChipTone.neutral),
      ]),
    );
  }

  Widget _tabs() {
    Widget tab(String label, int i) => Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _tab = i),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                color: _tab == i ? AppTokens.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(label,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: _tab == i ? Colors.white : AppTokens.textMuted)),
            ),
          ),
        );
    return AppCard(
      padding: const EdgeInsets.all(6),
      child: Row(children: [tab('Personal info', 0), tab('Business info', 1)]),
    );
  }

  /// One labelled row. [trailing] is usually Edit or a copy button.
  Widget _row(String label, String value,
      {Widget? trailing, Widget? badge, String? sub, bool last = false}) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
                if (badge != null) ...[const SizedBox(width: 8), badge],
              ]),
              const SizedBox(height: 6),
              Text(value.isEmpty ? '-' : value, style: const TextStyle(fontSize: 16)),
              if (sub != null && sub.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(sub, style: const TextStyle(fontSize: 13, color: AppTokens.textMuted)),
              ],
            ]),
          ),
          if (trailing != null) trailing,
        ]),
      ),
      if (!last) const Divider(height: 1),
    ]);
  }

  Widget _edit(VoidCallback onTap) => TextButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.edit_outlined, size: 18),
        label: const Text('Edit'),
      );

  Widget _copyBtn(String text, String what) => IconButton(
        onPressed: () => _copy(text, what),
        icon: const Icon(Icons.copy, size: 20, color: AppTokens.primary),
      );

  Widget _personal() {
    final u = _u!;
    final phone = _phone(u.phoneNumber);
    final owner = '${_s(u.firstName)} ${_s(u.lastName)}'.trim();
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(children: [
        _row('Owner name', owner),
        _row('Primary contact', phone,
            badge: const StatusChip('Login account', tone: ChipTone.success),
            trailing: _copyBtn(phone, 'Number')),
        _row('Email address', _s(u.emailAddress),
            trailing: _copyBtn(_s(u.emailAddress), 'Email'), last: true),
      ]),
    );
  }

  Widget _business() {
    final u = _u!;
    final phone = _phone(u.phoneNumber);
    final mode = _int(u.pickupPreference, 1).clamp(1, _pickupModes.length);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(children: [
        _row('Business name', _s(u.companyName)),
        _row('Primary contact number', phone, trailing: _edit(_editPhone)),
        _row('Pickup address', _s(u.pickLocation),
            sub: _zoneName, trailing: _edit(_editPickup)),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Pickup mode', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            RadioGroup<int>(
              groupValue: mode,
              onChanged: (v) {
                if (v != null && v != mode) _save({'pickupPreference': '$v'});
              },
              child: Row(children: [
                for (var i = 0; i < _pickupModes.length; i++)
                  Expanded(
                    child: RadioListTile<int>(
                      value: i + 1,
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(_pickupModes[i], style: const TextStyle(fontSize: 14)),
                    ),
                  ),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _payment() {
    final m = _int(_u!.paymentMethod, 1).clamp(1, _methods.length);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(children: [
        ListTile(
          title: const Text('Default method', style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('${_methods[m - 1]}  ${_methodNumber(m)}'.trim(),
              style: const TextStyle(color: AppTokens.primary)),
          trailing: const Icon(Icons.chevron_right),
          onTap: _chooseDefaultMethod,
        ),
        const Divider(height: 1),
        ListTile(
          title: const Text('Payment methods', style: TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text('Withdrawal: ${_withdrawals[(_int(_u!.withdrawal, 1) - 1).clamp(0, _withdrawals.length - 1)]}',
              style: const TextStyle(color: AppTokens.textMuted)),
          trailing: const Icon(Icons.chevron_right),
          onTap: _editPaymentMethods,
        ),
      ]),
    );
  }
}

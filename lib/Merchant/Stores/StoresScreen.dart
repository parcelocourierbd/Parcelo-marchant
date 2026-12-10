import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';
import '../../core/i18n.dart';
import 'stores_repo.dart';

class StoresScreen extends StatefulWidget {
  const StoresScreen({super.key});

  @override
  State<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends State<StoresScreen> {
  final _repo = StoresRepo.instance;
  List<Store> _stores = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    if (Get.arguments == 'new') {
      WidgetsBinding.instance.addPostFrameCallback((_) => _edit());
    }
  }

  Future<void> _load() async {
    final s = await _repo.list();
    if (mounted) setState(() {
      _stores = s;
      _loading = false;
    });
  }

  Future<void> _edit([Store? existing]) async {
    final name = TextEditingController(text: existing?.name);
    final phone = TextEditingController(text: existing?.phone);
    final addr = TextEditingController(text: existing?.address);
    final key = GlobalKey<FormState>();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => Theme(
        data: AppTheme.light(),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.of(c).viewInsets.bottom),
          child: Form(
            key: key,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(existing == null ? 'Add store' : 'Edit store', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              TextFormField(controller: name, decoration: const InputDecoration(hintText: 'Store name'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
              const SizedBox(height: 10),
              TextFormField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(hintText: 'Phone'), validator: (v) => (v == null || v.length != 11) ? '11 digits' : null),
              const SizedBox(height: 10),
              TextFormField(controller: addr, maxLines: 2, decoration: const InputDecoration(hintText: 'Pickup address'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (key.currentState!.validate()) Navigator.pop(c, true);
                  },
                  child: const Text('Save'),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
    if (ok == true) {
      await _repo.save(Store(
        id: existing?.id ?? 'st${DateTime.now().millisecondsSinceEpoch}',
        name: name.text.trim(),
        phone: phone.text.trim(),
        address: addr.text.trim(),
        isDefault: existing?.isDefault ?? false,
      ));
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.light(),
      child: Scaffold(
        appBar: AppBar(title: Text(I18n.tr('Stores'))),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _edit(),
          icon: const Icon(Icons.add),
          label: Text(I18n.tr('Add store')),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(AppTokens.gap),
                children: [
                  if (_repo.isDemo) const DemoDataBanner(),
                  const SizedBox(height: 12),
                  for (final s in _stores) ...[
                    AppCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(s.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
                          if (s.isDefault) StatusChip(I18n.tr('Default'), tone: ChipTone.success),
                        ]),
                        const SizedBox(height: 4),
                        Text(s.phone, style: const TextStyle(color: AppTokens.textMuted)),
                        Text(s.address, style: const TextStyle(color: AppTokens.textMuted)),
                        Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                          if (!s.isDefault)
                            TextButton(onPressed: () async { await _repo.setDefault(s.id); _load(); }, child: Text(I18n.tr('Make default'))),
                          TextButton(onPressed: () => _edit(s), child: Text(I18n.tr('Edit'))),
                          if (!s.isDefault)
                            TextButton(onPressed: () async { await _repo.remove(s.id); _load(); }, child: Text(I18n.tr('Delete'), style: const TextStyle(color: AppTokens.danger))),
                        ]),
                      ]),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
      ),
    );
  }
}

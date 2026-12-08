/// DEMO DATA LAYER — no stores API exists yet. Swap [StoresRepo.instance]
/// for an API-backed class later; the screen won't change.
class Store {
  final String id;
  String name;
  String phone;
  String address;
  bool isDefault;
  Store({required this.id, required this.name, required this.phone, required this.address, this.isDefault = false});
}

abstract class StoresRepo {
  static StoresRepo instance = DemoStoresRepo();
  bool get isDemo;
  Future<List<Store>> list();
  Future<void> save(Store s);
  Future<void> setDefault(String id);
  Future<void> remove(String id);
}

class DemoStoresRepo implements StoresRepo {
  final List<Store> _stores = [
    Store(id: 'st1', name: 'Main store', phone: '01700000000', address: 'Demo address', isDefault: true),
  ];

  @override
  bool get isDemo => true;

  @override
  Future<List<Store>> list() async => List.of(_stores);

  @override
  Future<void> save(Store s) async {
    final i = _stores.indexWhere((e) => e.id == s.id);
    if (i >= 0) {
      _stores[i] = s;
    } else {
      _stores.add(s);
    }
  }

  @override
  Future<void> setDefault(String id) async {
    for (final s in _stores) {
      s.isDefault = s.id == id;
    }
  }

  @override
  Future<void> remove(String id) async {
    _stores.removeWhere((e) => e.id == id && !e.isDefault);
  }
}

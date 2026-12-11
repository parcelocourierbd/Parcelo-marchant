import 'dart:convert';
import 'package:get_storage/get_storage.dart';

/// Saved order templates (a regular customer or a regular product), kept on
/// this phone per account. No API involved.
class OrderTemplate {
  final String name;
  final Map<String, String> fields; // name, phone, address, cod, weight, items, note
  OrderTemplate(this.name, this.fields);

  Map<String, dynamic> toJson() => {'name': name, 'fields': fields};
  static OrderTemplate fromJson(Map<String, dynamic> j) =>
      OrderTemplate('${j['name']}', Map<String, String>.from((j['fields'] as Map).map((k, v) => MapEntry('$k', '$v'))));
}

class OrderTemplates {
  static final _box = GetStorage();
  static String get _key => 'orderTemplates_${_box.read('storageUser')}';

  static List<OrderTemplate> all() {
    try {
      final raw = _box.read(_key);
      if (raw is! String) return [];
      return (jsonDecode(raw) as List).map((e) => OrderTemplate.fromJson(Map<String, dynamic>.from(e as Map))).toList();
    } catch (_) {
      return [];
    }
  }

  static void _write(List<OrderTemplate> l) => _box.write(_key, jsonEncode(l.map((e) => e.toJson()).toList()));

  /// Same name replaces the old one.
  static void save(OrderTemplate t) {
    final l = all()..removeWhere((e) => e.name.toLowerCase() == t.name.toLowerCase());
    l.insert(0, t);
    _write(l.take(50).toList());
  }

  static void remove(String name) {
    _write(all()..removeWhere((e) => e.name == name));
  }
}

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../Models/ParcelModel.dart';
import '../Models/ParcelTypeModel.dart';
import '../Network/MerchantNetwork.dart';

/// Status id -> title, from GET api/parcelType.
/// Titles are stored in GetStorage under the status id, exactly like the old
/// app did, so older screens keep working.
class StatusNames {
  static final _box = GetStorage();
  static Future<void>? _inflight;
  static bool _loaded = false;

  /// Safe to call many times; loads once (or again with [force]).
  static Future<void> ensureLoaded({bool force = false}) {
    if (_loaded && !force) return Future.value();
    return _inflight ??= _fetch().whenComplete(() => _inflight = null);
  }

  static Future<void> _fetch() async {
    try {
      final r = await http.get(Uri.parse('${MerchantNetwork.rootUrl}api/parcelType'));
      if (r.statusCode != 200) return;
      dynamic data = json.decode(r.body);
      // Accept a bare list or a wrapper like {"data": [...]}.
      if (data is Map) {
        data = data.values.firstWhere((v) => v is List, orElse: () => const []);
      }
      if (data is! List) return;
      for (final j in data) {
        if (j is! Map) continue;
        final t = ParcelTypeModel.fromJson(Map<String, dynamic>.from(j));
        if (t.title.isNotEmpty) _box.write(t.id.toString(), t.title);
      }
      _loaded = true;
    } catch (e) {
      debugPrint('parcelType load failed: $e');
    }
  }

  /// Title for a status id. New entries without a known status read "Pending".
  static String title(Object? id) {
    final s = id?.toString().trim() ?? '';
    final stored = s.isEmpty ? null : _box.read(s);
    if (stored != null && stored.toString().trim().isNotEmpty) return stored.toString();
    if (s.isEmpty || s == '0' || s == '1') return 'Pending';
    return 'Status $s';
  }
}

/// Every parcel of the merchant, loaded once and shared by the Dashboard and
/// Deliveries tabs, so both always show the same numbers.
/// Uses only GET api/merchant/parcels/{offset}.
class ParcelStore extends ChangeNotifier {
  ParcelStore._();
  static final ParcelStore instance = ParcelStore._();

  final List<Parcels> items = [];
  bool loading = false;
  String? error;
  DateTime? updated;
  Future<void>? _run;

  Future<void> loadAll({bool force = false}) {
    if (_run != null) return _run!;
    if (!force && updated != null && DateTime.now().difference(updated!) < const Duration(minutes: 2)) {
      return Future.value();
    }
    return _run = _doLoad().whenComplete(() => _run = null);
  }

  Future<void> _doLoad() async {
    loading = true;
    error = null;
    notifyListeners();
    final net = MerchantNetwork();
    final fresh = <Parcels>[];
    final seen = <String>{};
    int added(List<Parcels> page) {
      var n = 0;
      for (final p in page) {
        final key = '${p.id ?? p.trackingCode}';
        if (seen.add(key)) {
          fresh.add(p);
          n++;
        }
      }
      return n;
    }

    try {
      await StatusNames.ensureLoaded();
      final first = await net.getParcels(0);
      added(first);
      if (items.isEmpty) {
        items.addAll(fresh);
        notifyListeners();
      }
      final step = first.length;
      if (step > 0) {
        const batch = 6;
        var offset = step;
        var done = false;
        while (!done && offset < 50000) {
          final pages = await Future.wait(
              [for (var i = 0; i < batch; i++) net.getParcels(offset + i * step)]);
          var newOnes = 0;
          for (final pg in pages) {
            newOnes += added(pg);
            if (pg.length < step) done = true;
          }
          if (newOnes == 0) done = true; // server ignored the offset
          offset += batch * step;
        }
      }
      items
        ..clear()
        ..addAll(fresh);
      updated = DateTime.now();
    } catch (e) {
      debugPrint('ParcelStore load failed: $e');
      if (fresh.isNotEmpty) {
        items
          ..clear()
          ..addAll(fresh);
        updated = DateTime.now();
      }
      error = items.isEmpty ? 'Could not load parcels. Pull down to retry.' : 'Some parcels could not be loaded.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}

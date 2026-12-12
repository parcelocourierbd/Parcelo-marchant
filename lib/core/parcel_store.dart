import 'widget_sync.dart';
import 'dart:async';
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
  String? _owner; // account the cached parcels belong to
  int _step = 20; // page size reported by the server
  Timer? _timer;
  int _ticks = 0;
  bool loading = false;
  String? error;
  DateTime? updated;
  Future<void>? _run;
  bool fromCache = false; // true while the list is the copy saved on the phone
  DateTime? cachedAt;
  DateTime? _lastSave;

  // The saved copy lives in its OWN small storage file and holds only the
  // newest parcels. (Keeping thousands of parcels in the shared settings file
  // made every small settings write slow and the app stopped responding.)
  static const _cacheKeep = 150;
  static Future<GetStorage>? _cacheBox;

  String get _cacheKey => 'p_$_owner';

  // ---- COD before cancel --------------------------------------------------
  // The server sets COD to 0 when a parcel is cancelled and keeps no copy.
  // So the app remembers the last COD > 0 it saw for every parcel (tracking
  // code -> amount, a few KB, in the same small storage file) and shows it as
  // "was ৳X" once the parcel is cancelled.
  final Map<String, num> _codSeen = {};
  String? _codOwner;
  Timer? _codTimer;

  String get _codKey => 'cod_$_owner';

  Future<void> _loadCodMemory() async {
    if (_codOwner == _owner || _owner == null) return;
    _codOwner = _owner;
    _codSeen.clear();
    try {
      final raw = (await _box()).read(_codKey);
      if (raw is String) {
        (jsonDecode(raw) as Map).forEach((k, v) {
          final n = num.tryParse('$v');
          if (n != null) _codSeen['$k'] = n;
        });
      }
    } catch (_) {}
  }

  void _observeCod(Iterable<Parcels> list) {
    var dirty = false;
    for (final p in list) {
      final code = p.trackingCode;
      final cod = num.tryParse(p.cod ?? '') ?? 0;
      if (code == null || cod <= 0) continue;
      if (_codSeen[code] != cod) {
        _codSeen[code] = cod;
        dirty = true;
      }
    }
    if (!dirty) return;
    _codTimer?.cancel();
    _codTimer = Timer(const Duration(seconds: 3), () async {
      try {
        await (await _box()).write(_codKey, jsonEncode(_codSeen));
      } catch (_) {}
    });
  }

  /// COD the parcel had before it was cancelled (0 if never seen).
  /// Only meaningful when the parcel's current COD is 0.
  num codBeforeCancel(String? trackingCode, String? currentCod) {
    if ((num.tryParse(currentCod ?? '') ?? 0) > 0) return 0;
    return _codSeen[trackingCode ?? ''] ?? 0;
  }

  Future<GetStorage> _box() => _cacheBox ??= GetStorage.init('parcelCache').then((_) => GetStorage('parcelCache'));

  /// Removes the big copy an earlier build kept in the shared settings file.
  void _dropLegacyCache() {
    try {
      final box = GetStorage();
      for (final k in box.getKeys<Iterable<dynamic>>().toList()) {
        if (k.toString().startsWith('parcelCache_')) box.remove(k.toString());
      }
    } catch (_) {}
  }

  /// Saves the newest parcels on the phone, so the app shows something
  /// without internet.
  Future<void> _saveCache({bool force = false}) async {
    final now = DateTime.now();
    if (!force && _lastSave != null && now.difference(_lastSave!) < const Duration(minutes: 5)) return;
    _lastSave = now;
    try {
      final box = await _box();
      final list = [for (final p in items.take(_cacheKeep)) p.toJson()];
      await box.write(_cacheKey, jsonEncode({'at': now.toIso8601String(), 'items': list}));
    } catch (e) {
      debugPrint('parcel cache save failed: $e');
    }
  }

  Future<void> _restoreCache() async {
    if (items.isNotEmpty || _owner == null) return;
    try {
      _dropLegacyCache();
      final box = await _box();
      final raw = box.read(_cacheKey);
      if (raw is! String || items.isNotEmpty) return;
      final m = jsonDecode(raw) as Map;
      final list = m['items'] as List;
      items.addAll(list.map((e) => Parcels.fromJson(Map<String, dynamic>.from(e as Map))));
      cachedAt = DateTime.tryParse('${m['at']}');
      fromCache = items.isNotEmpty;
      _notify();
    } catch (e) {
      debugPrint('parcel cache restore failed: $e');
    }
  }

  void _notify() => scheduleMicrotask(() {
        notifyListeners();
        WidgetSync.update();
      });

  static String _key(Parcels p) => '${p.id ?? p.trackingCode}';

  /// Parcels must never leak between accounts: drop the cache when the
  /// logged-in merchant changed (logout/login, new registration).
  void _checkOwner() {
    final now = GetStorage().read('storageUser')?.toString();
    if (_owner != now) {
      items.clear();
      updated = null;
      error = null;
      _owner = now;
      _notify();
    }
  }

  void clear() {
    if (_owner != null) {
      final key = _cacheKey;
      _box().then((b) => b.remove(key)).catchError((_) {});
    }
    _codSeen.clear();
    _codOwner = null;
    fromCache = false;
    items.clear();
    updated = null;
    _owner = null;
    _notify();
  }

  /// Keeps the numbers live while the app is open: every minute the newest
  /// pages are re-read (new orders + status changes), every 10 minutes the
  /// whole list is re-read (older parcels that changed status).
  void startAutoRefresh() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      _ticks++;
      if (_ticks % 10 == 0) {
        loadAll(force: true, silent: true);
      } else {
        refreshRecent();
      }
    });
  }

  void stopAutoRefresh() {
    _timer?.cancel();
    _timer = null;
  }

  /// Re-reads the newest [pages] pages and merges them into the list:
  /// changed parcels are replaced, brand new ones are added on top.
  Future<void> refreshRecent({int pages = 4}) async {
    _checkOwner();
    // A load already running may have started before the new order existed:
    // wait for it, then read the newest pages again.
    if (_run != null) {
      try {
        await _run;
      } catch (_) {}
    }
    if (items.isEmpty) return loadAll(force: true, silent: true);
    try {
      final net = MerchantNetwork();
      final res = await Future.wait([for (var i = 0; i < pages; i++) net.getParcels(i * _step)]);
      final at = <String, int>{for (var i = 0; i < items.length; i++) _key(items[i]): i};
      final fresh = <Parcels>[];
      final seen = <String>{};
      var changed = false;
      for (final pg in res) {
        for (final p in pg) {
          final k = _key(p);
          final i = at[k];
          if (i != null) {
            items[i] = p;
            changed = true;
          } else if (seen.add(k)) {
            fresh.add(p);
          }
        }
      }
      if (fresh.isNotEmpty) {
        items.insertAll(0, fresh);
        changed = true;
      }
      _observeCod(items);
      if (changed) {
        updated = DateTime.now();
        fromCache = false;
        _saveCache();
        _notify();
      }
    } catch (e) {
      debugPrint('refreshRecent failed: $e');
    }
  }

  Future<void> loadAll({bool force = false, bool silent = false}) {
    _checkOwner();
    _loadCodMemory().then((_) => _observeCod(items));
    _restoreCache(); // async, fills the list only if it is still empty
    if (_run != null) return _run!;
    if (!force && updated != null && DateTime.now().difference(updated!) < const Duration(minutes: 2)) {
      return Future.value();
    }
    return _run = _doLoad(silent).whenComplete(() => _run = null);
  }

  Future<void> _doLoad(bool silent) async {
    if (!silent) {
      loading = true;
      error = null;
      _notify();
    }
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
      await StatusNames.ensureLoaded(force: true);
      final first = await net.getParcels(0);
      added(first);
      if (items.isEmpty) {
        items.addAll(fresh);
        _notify();
      }
      final step = first.length;
      if (step > 0) _step = step;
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
      fromCache = false;
      error = null;
      _observeCod(items);
      _saveCache(force: true);
    } catch (e) {
      debugPrint('ParcelStore load failed: $e');
      if (fresh.isNotEmpty) {
        items
          ..clear()
          ..addAll(fresh);
        updated = DateTime.now();
        fromCache = false;
      }
      if (items.isEmpty) {
        error = 'Could not load parcels. Pull down to retry.';
      } else if (fromCache) {
        final t = cachedAt;
        error = 'No connection. Showing data saved${t == null ? '' : ' at ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}'}.';
      } else {
        error = 'Some parcels could not be loaded.';
      }
    } finally {
      loading = false;
      _notify();
    }
  }
}

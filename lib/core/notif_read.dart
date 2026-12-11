import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import '../Models/quick_tech_notification_model.dart';

/// Read state of notifications.
///
/// The server only tells us `is_read` and has no endpoint to change it, so
/// the notifications a merchant has opened are remembered on the phone
/// (per account). A notification is unread when the server says so AND it
/// was not opened here.
class NotifRead {
  static final _box = GetStorage();
  static final ValueNotifier<int> count = ValueNotifier<int>(_initial());

  static int _initial() {
    final v = _box.read('notificationCount');
    return v is int ? v : 0;
  }

  static String get _key => 'readNotifs_${_box.read('storageUser')}';

  static Set<int>? _mem; // kept in memory: the list can be long
  static String? _memKey;

  static Set<int> _ids() {
    final k = _key;
    if (_mem != null && _memKey == k) return _mem!;
    final raw = _box.read(k);
    _memKey = k;
    return _mem = raw is List ? raw.map((e) => int.tryParse('$e')).whereType<int>().toSet() : <int>{};
  }

  static bool isUnread(Notifications n) {
    final serverUnread = (n.isRead ?? '0') == '0';
    if (!serverUnread) return false;
    final id = n.id;
    return id == null || !_ids().contains(id);
  }

  /// Recomputes the badge from a fresh server answer.
  static void sync(QuickTechNotificationModel m) {
    final list = m.notifications ?? [];
    final total = m.totalCount ?? 0;
    int c;
    if (list.isNotEmpty && list.length >= total) {
      c = list.where(isUnread).length;
    } else {
      // Server count may cover more rows than were sent: subtract the ones
      // opened here that the server still calls unread.
      final ids = _ids();
      final opened = list.where((n) => (n.isRead ?? '0') == '0' && n.id != null && ids.contains(n.id)).length;
      c = (total - opened).clamp(0, total);
    }
    _set(c);
  }

  static void markRead(Notifications n, List<Notifications> all) {
    final id = n.id;
    if (id == null) return;
    final s = _ids()..add(id);
    _box.write(_key, s.toList());
    _recount(all);
  }

  static void markAll(List<Notifications> all) {
    final s = _ids()..addAll(all.map((e) => e.id).whereType<int>());
    _box.write(_key, s.toList());
    _set(0);
  }

  static void _recount(List<Notifications> all) => _set(all.where(isUnread).length);

  static void _set(int c) {
    _box.write('notificationCount', c);
    count.value = c;
  }
}

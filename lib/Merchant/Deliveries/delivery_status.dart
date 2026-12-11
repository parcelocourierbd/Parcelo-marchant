import '../../design/widgets.dart';

/// Groups raw status titles (from the /api/parcelType list, saved in
/// GetStorage by id) into the tabs shown in the Deliveries screen.
///
/// IMPORTANT: matching is by keyword on the title, because the real list of
/// status titles lives on the server. Check your titles and adjust the
/// keyword lists below if a parcel lands in the wrong tab.
enum DeliveryGroup { active, risky, noEntry, completed, returned, cancelled }

class DeliveryStatus {
  static const _delivered = ['deliver', 'complete', 'success'];
  static const _returned = ['return'];
  static const _cancelled = ['cancel'];
  static const _noEntry = ['no entry', 'noentry', 'no-entry'];
  static const _risky = ['hold', 'reschedul', 'pending return', 'return pending', 'failed', 'unreachable'];

  static DeliveryGroup groupOf(String title) {
    final t = title.toLowerCase();
    if (_noEntry.any(t.contains)) return DeliveryGroup.noEntry;
    // "return pending" style titles are risky, not already returned.
    if (_risky.any(t.contains)) return DeliveryGroup.risky;
    if (_cancelled.any(t.contains)) return DeliveryGroup.cancelled;
    if (_returned.any(t.contains)) return DeliveryGroup.returned;
    if (_isDelivered(t)) return DeliveryGroup.completed;
    return DeliveryGroup.active;
  }

  /// "Delivered", "Partial delivered", "Completed"... but NOT "At Delivery HUB",
  /// "Assigned for delivery" or "Out for delivery", which are still on the way.
  static bool _isDelivered(String t) {
    const onTheWay = ['assign', 'hub', 'pending', 'out for', 'on the way', 'will be', 'to be', 'ready'];
    if (onTheWay.any(t.contains)) return false;
    return _delivered.any(t.contains) && !(t.contains('deliver') && !t.contains('delivered'));
  }

  static ChipTone toneOf(DeliveryGroup g) {
    switch (g) {
      case DeliveryGroup.completed:
        return ChipTone.success;
      case DeliveryGroup.risky:
      case DeliveryGroup.noEntry:
        return ChipTone.warning;
      case DeliveryGroup.returned:
      case DeliveryGroup.cancelled:
        return ChipTone.danger;
      case DeliveryGroup.active:
        return ChipTone.info;
    }
  }
}

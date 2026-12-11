import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';
import '../Merchant/Deliveries/delivery_status.dart';
import 'parcel_store.dart';

/// Pushes three numbers to the Android home screen widget. Never throws:
/// a missing widget or an unsupported phone must not affect the app.
class WidgetSync {
  static const _provider = 'com.example.percelo_merchant.ParceloWidgetProvider';
  static String? _last;

  static Future<void> update() async {
    try {
      final box = GetStorage();
      final items = ParcelStore.instance.items;
      final now = DateTime.now();
      var today = 0, active = 0;
      for (final p in items) {
        final d = DateTime.tryParse(p.createdAt ?? '');
        if (d != null && d.year == now.year && d.month == now.month && d.day == now.day) today++;
        if (DeliveryStatus.groupOf(StatusNames.title(p.status)) == DeliveryGroup.active) active++;
      }
      final due = num.tryParse('${box.read('widgetDue') ?? 0}') ?? 0;
      final fmt = NumberFormat.decimalPattern();
      final w = {
        'w_due': '৳${fmt.format(due.round())}',
        'w_today': 'Today: $today ${today == 1 ? 'order' : 'orders'}',
        'w_active': 'On the way: $active',
      };
      final sig = w.values.join('|');
      if (sig == _last) return; // nothing changed
      _last = sig;
      for (final e in w.entries) {
        await HomeWidget.saveWidgetData<String>(e.key, e.value);
      }
      await HomeWidget.updateWidget(qualifiedAndroidName: _provider);
    } catch (e) {
      debugPrint('widget sync skipped: $e');
    }
  }
}

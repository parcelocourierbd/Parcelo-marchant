import 'package:flutter/foundation.dart';

/// Lets any screen switch the bottom-nav tab of MerchantShell
/// (0 Dashboard, 1 Deliveries, 2 Invoices, 3 Requests).
class ShellNav {
  static final ValueNotifier<int> tab = ValueNotifier<int>(0);
}

import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

/// Dark mode.
///
/// The app's colours are fixed constants, so dark mode is done at the very
/// top of the app: the whole picture is colour-inverted and the hue turned
/// back by 180 degrees. Greens stay green and reds stay red, only light and
/// dark swap. Pictures (logo, banners) are put through the same filter once
/// more by [DarkSafe], which brings them back to their real colours.
class DarkMode {
  static final _box = GetStorage();
  static final ValueNotifier<bool> on = ValueNotifier<bool>(_box.read('darkMode') == true);

  static Future<void> set(bool v) async {
    on.value = v;
    await _box.write('darkMode', v);
  }

  /// Does nothing. Used in light mode so the widget tree keeps the same shape
  /// when the switch is flipped (otherwise the whole app would restart).
  static const ColorFilter none = ColorFilter.mode(Colors.transparent, BlendMode.dst);

  // out = 255 - HueRotate180(colour)  (CSS invert(1) hue-rotate(180deg))
  static const ColorFilter filter = ColorFilter.matrix(<double>[
    0.574, -1.43, -0.144, 0, 255,
    -0.426, 0.57, -0.144, 0, 255,
    -0.426, -1.43, 1.856, 0, 255,
    0, 0, 0, 1, 0,
  ]);
}

/// Whole-app wrapper, used from MaterialApp.builder.
class DarkModeWrapper extends StatelessWidget {
  final Widget child;
  const DarkModeWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: DarkMode.on,
      builder: (_, dark, __) =>
          ColorFiltered(colorFilter: dark ? DarkMode.filter : DarkMode.none, child: child),
    );
  }
}

/// Keeps a picture in its real colours while dark mode is on.
class DarkSafe extends StatelessWidget {
  final Widget child;
  const DarkSafe({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: DarkMode.on,
      builder: (_, dark, __) =>
          ColorFiltered(colorFilter: dark ? DarkMode.filter : DarkMode.none, child: child),
    );
  }
}

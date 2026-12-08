import 'package:flutter/material.dart';

/// Parcelo design tokens. Keep every colour/radius/spacing here so the
/// whole app can be re-skinned from one file.
class AppTokens {
  static const Color primary = Color(0xFF068D69); // Parcelo green (existing brand)
  static const Color primaryDark = Color(0xFF046B50);
  static const Color primarySoft = Color(0xFFE3F4EE);
  static const Color accent = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFDECEC);
  static const Color info = Color(0xFF2563EB);
  static const Color infoSoft = Color(0xFFE8F0FE);
  static const Color warnSoft = Color(0xFFFFF4E0);

  static const Color bg = Color(0xFFF4F6F7);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE2E6E9);
  static const Color text = Color(0xFF14201C);
  static const Color textMuted = Color(0xFF6B7773);

  static const double radius = 14;
  static const double gap = 16;
}

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppTokens.primary,
      primary: AppTokens.primary,
      surface: AppTokens.surface,
    );
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: c),
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppTokens.bg,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppTokens.surface,
        foregroundColor: AppTokens.text,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTokens.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: border(AppTokens.border),
        enabledBorder: border(AppTokens.border),
        focusedBorder: border(AppTokens.primary),
        hintStyle: const TextStyle(color: AppTokens.textMuted),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTokens.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTokens.primary,
          side: const BorderSide(color: AppTokens.primary),
          minimumSize: const Size(0, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}

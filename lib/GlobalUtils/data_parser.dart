import 'package:intl/intl.dart';

class DataParser {
  // Parse to String
  static String? toStringValue(dynamic value, {String? defaultValue}) {
    if (value == null) return defaultValue;

    if (value is String) {
      return value.isNotEmpty ? value : defaultValue;
    }

    if (value is int || value is double || value is bool) {
      return value.toString();
    }

    return defaultValue;
  }

  static DateTime? parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString().trim());
  }

  // Parse to Int
  static int? toInt(dynamic value, {int? defaultValue}) {
    if (value == null) return defaultValue;

    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      final trimmed = value.trim();
      final parsedInt = int.tryParse(trimmed);
      if (parsedInt != null) return parsedInt;
      final parsedDouble = double.tryParse(trimmed);
      if (parsedDouble != null) return parsedDouble.toInt();
      return defaultValue;
    }
    if (value is bool) return value ? 1 : 0;

    return defaultValue;
  }

  // Parse to Double
  static double? toDouble(dynamic value, {double? defaultValue}) {
    if (value == null) return defaultValue;

    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value.trim()) ?? defaultValue;
    if (value is bool) return value ? 1.0 : 0.0;

    return defaultValue;
  }

  // Parse to Bool
  static bool? toBool(dynamic value, {bool? defaultValue}) {
    if (value == null) return defaultValue;

    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is double) return value == 1.0;

    if (value is String) {
      final v = value.trim().toLowerCase();
      if (v == 'true' || v == '1' || v == 'yes') return true;
      if (v == 'false' || v == '0' || v == 'no') return false;
      return defaultValue;
    }

    return defaultValue;
  }
}

String formatDate(String date) {
  final DateTime dateTime = DateTime.parse(date);
  return DateFormat('dd MMM, yyyy').format(dateTime);
}

/// Pulls order fields out of a pasted customer message. Plain pattern
/// matching (no AI, works offline). Always review the result.
class ParsedOrder {
  String? name, phone, address, amount;
}

class MessageParser {
  static const _bn = '০১২৩৪৫৬৭৮৯';

  static String _digits(String s) {
    final b = StringBuffer();
    for (final ch in s.split('')) {
      final i = _bn.indexOf(ch);
      b.write(i >= 0 ? '$i' : ch);
    }
    return b.toString();
  }

  static ParsedOrder parse(String raw) {
    final text = _digits(raw);
    final out = ParsedOrder();

    final phone = RegExp(r'(?:\+?88)?\s*(01[3-9][\s-]?\d{2}[\s-]?\d{6})').firstMatch(text);
    if (phone != null) out.phone = phone.group(1)!.replaceAll(RegExp(r'[\s-]'), '');

    final amount = RegExp(r'(?:৳|tk\.?|taka|cod|collect(?:ion)?)\s*[:=-]?\s*(\d[\d,]*)', caseSensitive: false).firstMatch(text) ??
        RegExp(r'(\d[\d,]*)\s*(?:৳|/-|tk\b|taka|টাকা)', caseSensitive: false).firstMatch(text);
    if (amount != null) out.amount = amount.group(1)!.replaceAll(',', '');

    String? labelled(List<String> keys) {
      for (final line in text.split('\n')) {
        for (final k in keys) {
          final m = RegExp('^\\s*$k\\s*[:=-]\\s*(.+)\$', caseSensitive: false).firstMatch(line);
          if (m != null) return m.group(1)!.trim();
        }
      }
      return null;
    }

    out.name = labelled(['name', 'নাম', 'customer']);
    out.address = labelled(['address', 'ঠিকানা', 'addr']);

    final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    out.name ??= lines.firstWhere(
      (l) => !RegExp(r'\d').hasMatch(l) && l.length <= 40,
      orElse: () => '',
    );
    if (out.name != null && out.name!.isEmpty) out.name = null;

    if (out.address == null) {
      final candidates = lines.where((l) => l != out.name && !(out.phone != null && l.replaceAll(RegExp(r'[\s-]'), '').contains(out.phone!)));
      if (candidates.isNotEmpty) {
        out.address = candidates.reduce((a, b) => a.length >= b.length ? a : b);
      }
    }
    return out;
  }
}

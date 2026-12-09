/// Reads a pasted/typed address (Bangla or English) and finds the district,
/// police station (thana), name and phone in it. Pure Dart, no network.
///
/// Matching works on a "sound skeleton": Bangla is turned into rough Latin
/// letters, then vowels and doubled letters are dropped, so
/// "বালিয়াকান্দি" and "Baliakandi" both become "blknd".
class ParsedAddress {
  String? name, phone, district, thana, village;
  final List<String> tokens; // loose words, for text with no labels
  ParsedAddress(this.tokens);
}

class AddressDetector {
  // ---- labels -------------------------------------------------------------
  static const _labels = <String, List<String>>{
    'phone': ['মোবাইল নাম্বার', 'মোবাইল নম্বর', 'মোবাইল', 'ফোন নাম্বার', 'ফোন নম্বর', 'ফোন', 'mobile number', 'phone number', 'mobile', 'phone'],
    'district': ['জেলা', 'district', 'zila'],
    'thana': ['থানা', 'উপজেলা', 'thana', 'upazila', 'upazilla'],
    'village': ['গ্রাম', 'এলাকা', 'village', 'area'],
    'name': ['নাম', 'customer name', 'name'],
  };

  static String _asciiDigits(String s) {
    const bn = '০১২৩৪৫৬৭৮৯';
    final b = StringBuffer();
    for (final ch in s.split('')) {
      final i = bn.indexOf(ch);
      b.write(i >= 0 ? '$i' : ch);
    }
    return b.toString();
  }

  static ParsedAddress parse(String raw) {
    final text = _asciiDigits(raw);
    final all = <MapEntry<String, String>>[
      for (final e in _labels.entries) for (final l in e.value) MapEntry(l, e.key),
    ]..sort((a, b) => b.key.length.compareTo(a.key.length));
    final alt = all.map((e) => RegExp.escape(e.key)).join('|');
    // label followed by : ঃ = or -
    final re = RegExp('($alt)\\s*[:：=ঃ\\-–]', caseSensitive: false);
    final ms = re.allMatches(text).toList();

    final out = ParsedAddress(_looseTokens(text));
    for (var i = 0; i < ms.length; i++) {
      final label = ms[i].group(1)!.toLowerCase();
      final key = all.firstWhere((e) => e.key.toLowerCase() == label).value;
      final end = i + 1 < ms.length ? ms[i + 1].start : text.length;
      var v = text.substring(ms[i].end, end).trim();
      v = v.replaceAll(RegExp(r'^[\s,.;]+|[\s,.;]+$'), '');
      if (v.isEmpty) continue;
      switch (key) {
        case 'phone':
          final m = RegExp(r'(?:\+?88)?(01[3-9][\s-]?\d{2}[\s-]?\d{6})').firstMatch(v);
          if (m != null) out.phone = m.group(1)!.replaceAll(RegExp(r'[\s-]'), '');
          break;
        case 'district':
          out.district ??= v;
          break;
        case 'thana':
          out.thana ??= v;
          break;
        case 'village':
          out.village ??= v;
          break;
        case 'name':
          out.name ??= v;
          break;
      }
    }
    // A phone number with no label.
    out.phone ??= RegExp(r'(?:\+?88)?(01[3-9]\d{8})').firstMatch(text.replaceAll(RegExp(r'[\s-]'), ''))?.group(1);
    return out;
  }

  static List<String> _looseTokens(String text) {
    return text
        .split(RegExp(r'[\s,.;:()\-–/|\n]+'))
        .map((t) => t.trim())
        .where((t) => t.length >= 3 && !RegExp(r'^\d+$').hasMatch(t))
        .toList();
  }

  // ---- bangla -> rough latin ------------------------------------------------
  static const _cons = {
    'ক': 'k', 'খ': 'kh', 'গ': 'g', 'ঘ': 'gh', 'ঙ': 'ng', 'চ': 'ch', 'ছ': 'ch', 'জ': 'j', 'ঝ': 'jh', 'ঞ': 'n',
    'ট': 't', 'ঠ': 'th', 'ড': 'd', 'ঢ': 'dh', 'ণ': 'n', 'ত': 't', 'থ': 'th', 'দ': 'd', 'ধ': 'dh', 'ন': 'n',
    'প': 'p', 'ফ': 'f', 'ব': 'b', 'ভ': 'bh', 'ম': 'm', 'য': 'j', 'র': 'r', 'ল': 'l', 'শ': 'sh', 'ষ': 'sh',
    'স': 's', 'হ': 'h', '\u09DC': 'r', '\u09DD': 'r', '\u09DF': 'y', 'ৎ': 't', 'ং': 'ng', 'ঃ': 'h',
  };
  static const _vowels = {
    'অ': 'o', 'আ': 'a', 'ই': 'i', 'ঈ': 'i', 'উ': 'u', 'ঊ': 'u', 'ঋ': 'ri', 'এ': 'e', 'ঐ': 'oi', 'ও': 'o', 'ঔ': 'ou',
    'া': 'a', 'ি': 'i', 'ী': 'i', 'ু': 'u', 'ূ': 'u', 'ৃ': 'ri', 'ে': 'e', 'ৈ': 'oi', 'ো': 'o', 'ৌ': 'ou',
  };

  static String toLatin(String s) {
    // Join letter + nukta into the single code points used in _cons.
    s = s
        .replaceAll(String.fromCharCodes([0x09AF, 0x09BC]), String.fromCharCode(0x09DF))
        .replaceAll(String.fromCharCodes([0x09A1, 0x09BC]), String.fromCharCode(0x09DC))
        .replaceAll(String.fromCharCodes([0x09A2, 0x09BC]), String.fromCharCode(0x09DD));
    final b = StringBuffer();
    for (final ch in s.split('')) {
      b.write(_cons[ch] ?? _vowels[ch] ?? (RegExp(r'[ঀ-৿]').hasMatch(ch) ? '' : ch));
    }
    return b.toString();
  }

  /// Sound skeleton used for matching Bangla and English spellings.
  static String skeleton(String s) {
    var t = toLatin(s).toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    for (final e in const {
      'chh': 'c', 'ch': 'c', 'sh': 's', 'kh': 'k', 'gh': 'g', 'th': 't', 'dh': 'd', 'ph': 'f', 'bh': 'b', 'jh': 'j', 'ng': 'n',
    }.entries) {
      t = t.replaceAll(e.key, e.value);
    }
    t = t
        .replaceAll('q', 'k')
        .replaceAll('x', 'k')
        .replaceAll('z', 'j')
        .replaceAll('v', 'b')
        .replaceAll('w', 'b')
        .replaceAll('y', '')
        .replaceAll(RegExp(r'[aeiou]'), '');
    return t.replaceAllMapped(RegExp(r'(.)\1+'), (m) => m.group(1)!);
  }

  static int _lev(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    var prev = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        cur[j] = [cur[j - 1] + 1, prev[j] + 1, prev[j - 1] + cost].reduce((x, y) => x < y ? x : y);
      }
      prev = cur;
    }
    return prev[b.length];
  }

  /// Distance between a query and a place name (compares the whole name and
  /// each word of it, so "ঢাকা" matches "Dhaka City").
  static int distance(String query, String name) {
    final q = skeleton(query);
    if (q.isEmpty) return 99;
    var best = _lev(q, skeleton(name));
    for (final w in name.split(RegExp(r'[\s,()\-]+'))) {
      final sw = skeleton(w);
      if (sw.isEmpty) continue;
      final d = _lev(q, sw);
      if (d < best) best = d;
    }
    return best;
  }

  /// Best item for the query, or null if nothing is close enough.
  /// [loose] allows one wrong letter (for words that came from a label).
  static T? best<T>(String query, List<T> items, String? Function(T) nameOf, {bool loose = false}) {
    final q = skeleton(query);
    if (q.length < 2) return null;
    T? pick;
    var pickD = 99;
    var tie = false;
    for (final it in items) {
      final n = nameOf(it);
      if (n == null) continue;
      final d = distance(query, n);
      if (d < pickD) {
        pickD = d;
        pick = it;
        tie = false;
      } else if (d == pickD) {
        tie = true;
      }
    }
    final limit = (loose && q.length >= 4) ? 1 : 0;
    if (pick == null || pickD > limit) return null;
    // Several equally good names: only trust an exact match.
    if (tie && pickD != 0) return null;
    return pick;
  }

  /// Tries each loose word of an unlabelled address against [items].
  static T? bestFromTokens<T>(List<String> tokens, List<T> items, String? Function(T) nameOf) {
    T? found;
    var foundLen = 0;
    for (final t in tokens) {
      final m = best<T>(t, items, nameOf);
      if (m != null && skeleton(t).length >= foundLen && skeleton(t).length >= 3) {
        found = m;
        foundLen = skeleton(t).length;
      }
    }
    return found;
  }
}

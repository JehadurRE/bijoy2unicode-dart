part of 'package:bijoy2unicode/bijoy2unicode.dart';

/// Canonical Bijoy bytes when several keys share one Unicode string.
const Map<String, String> _preferredBijoy = {
  'া': 'v',
  'ি': 'w',
  'ী': 'x',
  'ু': 'y',
  'ূ': '~',
  'ৃ': '\u201e',
  'ে': '\u2020',
  'ৈ': '\u02c6',
  'ৗ': '\u0160',
  '্ব': '^',
  '্র': '\u00aa',
  'র্': '\u00a9',
  '্য': '\u00a8',
  '্ল': '\u00ac',
  '্ম': '\u00a5',
  '।': '|',
  'ক্ষ': '\u00b6',
  'আ': 'Av',
  'ঁ': 'u',
  'ং': 's',
  'ঃ': 't',
  'ৎ': 'r',
};

bool _unicodeWorthInverting(String unicode) {
  for (final cp in unicode.runes) {
    if (cp >= 0x0980 && cp <= 0x09FF) return true;
    if (cp == 0x0964 || cp == 0x0965) return true;
  }
  return false;
}

List<(String, String)>? _inversePairs;

List<(String, String)> _inverseMap() {
  final cached = _inversePairs;
  if (cached != null) return cached;
  final best = <String, String>{};
  for (final pair in _conversionMap) {
    final bijoy = pair.$1;
    final unicode = pair.$2;
    if (bijoy.isEmpty || !_unicodeWorthInverting(unicode)) continue;
    final existing = best[unicode];
    if (existing == null || bijoy.length < existing.length) {
      best[unicode] = bijoy;
    }
  }
  best.addAll(_preferredBijoy);
  final entries = best.entries.toList()
    ..sort((a, b) {
      final byLen = b.key.length.compareTo(a.key.length);
      if (byLen != 0) return byLen;
      return a.key.compareTo(b.key);
    });
  _inversePairs = [for (final entry in entries) (entry.key, entry.value)];
  return _inversePairs!;
}

String _applyInverse(String text) {
  final table = _inverseMap();
  final out = StringBuffer();
  var i = 0;
  while (i < text.length) {
    var matched = false;
    for (final pair in table) {
      final key = pair.$1;
      if (key.length > text.length - i) continue;
      if (text.startsWith(key, i)) {
        out.write(pair.$2);
        i += key.length;
        matched = true;
        break;
      }
    }
    if (!matched) {
      out.write(text[i]);
      i += 1;
    }
  }
  return out.toString();
}

List<String> _units(String text) =>
    [for (var i = 0; i < text.length; i++) text[i]];

/// Put chandrabindu after a following vowel sign, matching converter output.
void _normalizeMarks(List<String> chars) {
  for (var i = 0; i < chars.length - 1; i++) {
    if (chars[i] == 'ঁ' && _isPostKar(chars[i + 1])) {
      final mark = chars[i + 1];
      chars[i + 1] = chars[i];
      chars[i] = mark;
    }
  }
}

/// Move ি ে ৈ and split ো ৌ so the pre-base kar sits before its cluster.
void _moveKarsToBijoy(List<String> chars) {
  var i = 0;
  while (i < chars.length) {
    final ch = chars[i];
    final isSplit = ch == 'ো' || ch == 'ৌ';
    if (ch != 'ি' && ch != 'ে' && ch != 'ৈ' && !isSplit) {
      i += 1;
      continue;
    }
    if (i == 0 || !_isClusterConsonant(chars[i - 1])) {
      i += 1;
      continue;
    }
    var start = i - 1;
    while (start >= 2 &&
        chars[start - 1] == _halant &&
        _isClusterConsonant(chars[start - 2])) {
      start -= 2;
    }
    final cluster = chars.sublist(start, i);
    final pre = isSplit ? 'ে' : ch;
    final post = ch == 'ো' ? 'া' : (ch == 'ৌ' ? 'ৗ' : null);
    final replacement = <String>[pre, ...cluster];
    if (post != null) replacement.add(post);
    chars.replaceRange(start, i + 1, replacement);
    i = start + replacement.length;
  }
}

/// Move a leading র্ to just after the consonant it qualifies.
void _moveRephToBijoy(List<String> chars) {
  var i = 0;
  while (i < chars.length - 1) {
    if (chars[i] == 'র' &&
        chars[i + 1] == _halant &&
        (i == 0 || chars[i - 1] != _halant) &&
        i + 2 < chars.length &&
        _isClusterConsonant(chars[i + 2])) {
      final consonant = chars[i + 2];
      chars.removeRange(i, i + 3);
      chars.insertAll(i, [consonant, 'র', _halant]);
      i += 3;
      continue;
    }
    i += 1;
  }
}

String _reorderUnicodeToBijoy(String input) {
  var text = input
      .replaceAll('অা', 'আ')
      .replaceAll('ড\u09bc', 'ড়')
      .replaceAll('ঢ\u09bc', 'ঢ়')
      .replaceAll('য\u09bc', 'য়')
      .replaceAll('$_halant$_halant', _halant);
  final chars = _units(text);
  _normalizeMarks(chars);
  _moveKarsToBijoy(chars);
  _moveRephToBijoy(chars);
  return chars.join();
}

/// Converts Unicode Bangla [input] to canonical Bijoy ANSI (SutonnyMJ).
///
/// Several Bijoy keys share one Unicode string. This picks one canonical
/// encoding, so the Bijoy text is not always byte-for-byte identical to a
/// particular legacy file. Running [bijoyToUnicode] on the result returns
/// [input] for ordinary Bangla.
///
/// Letters outside the Bangla block, including English, are left unchanged.
///
/// ```dart
/// unicodeToBijoy('আমার সোনার বাংলা'); // Avgvi †mvbvi evsjv
/// ```
String unicodeToBijoy(String input) {
  if (input.isEmpty) return input;
  return _applyInverse(_reorderUnicodeToBijoy(input));
}

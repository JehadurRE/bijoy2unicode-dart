part of 'package:bijoy2unicode/bijoy2unicode.dart';

/// JavaScript `String.slice`, including negative indexes and a clamped end.
String _slice(String s, int start, [int? end]) {
  final len = s.length;
  var from = start < 0 ? len + start : start;
  var to = end == null ? len : (end < 0 ? len + end : end);
  if (from < 0) from = 0;
  if (to < 0) to = 0;
  if (from > len) from = len;
  if (to > len) to = len;
  if (to < from) to = from;
  return s.substring(from, to);
}

String _ch(String s, int i) => (i < 0 || i >= s.length) ? '' : s[i];

bool _isPreKar(String c) => c == 'ি' || c == 'ৈ' || c == 'ে';

bool _isPostKar(String c) =>
    c == 'া' ||
    c == 'ো' ||
    c == 'ৌ' ||
    c == 'ৗ' ||
    c == 'ু' ||
    c == 'ূ' ||
    c == 'ী' ||
    c == 'ৃ';

bool _isKar(String c) => _isPreKar(c) || _isPostKar(c);

bool _isBanjon(String c) {
  if (c.isEmpty) return false;
  return 'কখগঘঙচছজঝঞটঠডঢণতথদধনপফবভমযরলশষসহ'.contains(c) ||
      c == 'ড়' ||
      c == 'ঢ়' ||
      c == 'য়' ||
      c == 'ৎ' ||
      c == 'ং' ||
      c == 'ঃ' ||
      c == 'ঁ';
}

bool _isClusterConsonant(String c) {
  if (c.isEmpty) return false;
  return 'কখগঘঙচছজঝঞটঠডঢণতথদধনপফবভমযরলশষসহড়ঢ়য়'.contains(c);
}

bool _isHalantChar(String c) => c == _halant;

bool _isSpaceChar(String c) => c == ' ' || c == '\t' || c == '\n' || c == '\r';

bool _isBengaliCp(int cp) =>
    (cp >= 0x0980 && cp <= 0x09FF) ||
    cp == 0x0964 ||
    cp == 0x0965 ||
    cp == 0x200C ||
    cp == 0x200D;

String _applyMap(String text, List<(String, String)> map) {
  var out = text;
  for (final pair in map) {
    final from = pair.$1;
    if (from.isEmpty || !out.contains(from)) continue;
    out = out.replaceAll(from, pair.$2);
  }
  return out;
}

/// Bijoy stores reph and pre-base kars in a different order than Unicode.
/// This is a direct port of the npm rearranger, including its pass order.
String _rearrange(String input) {
  var str = input;
  var i = 0;

  while (i < str.length) {
    if (i < str.length - 1 &&
        _ch(str, i) == 'র' &&
        _isHalantChar(_ch(str, i + 1)) &&
        _isHalantChar(_ch(str, i - 1))) {
      var j = 1;
      while (true) {
        if (i - j < 0) break;
        if (_isBanjon(_ch(str, i - j)) && _isHalantChar(_ch(str, i - j - 1))) {
          j += 2;
        } else if (j == 1 && _isKar(_ch(str, i - j))) {
          j += 1;
        } else {
          break;
        }
      }
      str = _slice(str, 0, i - j) +
          _ch(str, i) +
          _ch(str, i + 1) +
          _slice(str, i - j, i) +
          _slice(str, i + 2);
      i += 1;
      continue;
    }
    i += 1;
  }

  // Trailing © reph: move র্ to just before the consonant it was typed after.
  i = 0;
  while (i < str.length - 1) {
    if (_ch(str, i) == 'র' &&
        _isHalantChar(_ch(str, i + 1)) &&
        i > 0 &&
        _isBanjon(_ch(str, i - 1)) &&
        !_isHalantChar(_ch(str, i - 2)) &&
        !(_isBanjon(_ch(str, i + 2)) && _isHalantChar(_ch(str, i + 3)))) {
      var j = 1;
      while (true) {
        if (i - j - 1 < 0) break;
        if (_isBanjon(_ch(str, i - j - 1)) && _isHalantChar(_ch(str, i - j))) {
          j += 2;
        } else {
          break;
        }
      }
      str = _slice(str, 0, i - j) +
          _ch(str, i) +
          _ch(str, i + 1) +
          _slice(str, i - j, i) +
          _slice(str, i + 2);
      i += 2;
      continue;
    }
    i += 1;
  }

  str = _applyMap(str, _proConversionMap);

  i = 0;
  while (i < str.length) {
    if (i < str.length - 1 &&
        _ch(str, i) == 'র' &&
        _isHalantChar(_ch(str, i + 1)) &&
        !_isHalantChar(_ch(str, i - 1)) &&
        _isHalantChar(_ch(str, i + 2))) {
      var j = 1;
      while (true) {
        if (i - j < 0) break;
        if (_isBanjon(_ch(str, i - j)) && _isHalantChar(_ch(str, i - j - 1))) {
          j += 2;
        } else if (j == 1 && _isKar(_ch(str, i - j))) {
          j += 1;
        } else {
          break;
        }
      }
      str = _slice(str, 0, i - j) +
          _ch(str, i) +
          _ch(str, i + 1) +
          _slice(str, i - j, i) +
          _slice(str, i + 2);
      i += 1;
      continue;
    }

    if (i > 0 &&
        _ch(str, i) == _halant &&
        (_isKar(_ch(str, i - 1)) || _ch(str, i - 1) == 'ঁ') &&
        i < str.length - 1) {
      str = _slice(str, 0, i - 1) +
          _ch(str, i) +
          _ch(str, i + 1) +
          _ch(str, i - 1) +
          _slice(str, i + 2);
    }

    if (i > 0 &&
        i < str.length - 1 &&
        _ch(str, i) == _halant &&
        _ch(str, i - 1) == 'র' &&
        _ch(str, i - 2) != _halant &&
        _isKar(_ch(str, i + 1))) {
      str = _slice(str, 0, i - 1) +
          _ch(str, i + 1) +
          _ch(str, i - 1) +
          _ch(str, i) +
          _slice(str, i + 2);
    }

    if (i < str.length - 1 &&
        _isPreKar(_ch(str, i)) &&
        !_isSpaceChar(_ch(str, i + 1))) {
      var temp = _slice(str, 0, i);
      var j = 1;
      while (i + j < str.length - 1 && _isBanjon(_ch(str, i + j))) {
        if (_isHalantChar(_ch(str, i + j + 1))) {
          j += 2;
        } else {
          break;
        }
      }
      temp += _slice(str, i + 1, i + j + 1);
      var l = 0;
      if (_ch(str, i) == 'ে' && _ch(str, i + j + 1) == 'া') {
        temp += 'ো';
        l = 1;
      } else if (_ch(str, i) == 'ে' && _ch(str, i + j + 1) == 'ৗ') {
        temp += 'ৌ';
        l = 1;
      } else {
        temp += _ch(str, i);
      }
      temp += _slice(str, i + j + l + 1);
      str = temp;
      i += j;
    }

    if (i < str.length - 1 &&
        _ch(str, i) == 'ঁ' &&
        _isPostKar(_ch(str, i + 1))) {
      str = _slice(str, 0, i) +
          _ch(str, i + 1) +
          _ch(str, i) +
          _slice(str, i + 2);
    }

    i += 1;
  }

  return str;
}

/// Full Bijoy ANSI to Unicode conversion, with no English preservation.
String _convertRaw(String src) {
  if (src.isEmpty) return src;
  var out = _applyMap(src, _preConversionMap);
  out = _applyMap(out, _conversionMap);
  out = _rearrange(out);
  out = _applyMap(out, _postConversionMap);
  return out;
}

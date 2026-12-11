/// Pure Dart conversion between Bijoy ANSI (SutonnyMJ) and Unicode Bangla.
///
/// The library has no package or native dependencies. It runs on Android,
/// iOS, Web, macOS, Windows, and Linux, including Flutter apps.
library;

part 'src/bijoy_maps.dart';
part 'src/convert.dart';
part 'src/reverse.dart';
part 'src/detect.dart';

/// A run of unmapped Bijoy bytes that remained after conversion.
///
/// [start] and [end] are indexes in the converted string, and [text] is the
/// leftover fragment itself.
final class BijoyLeftover {
  /// Creates a leftover covering `[start, end)` of the converted text.
  const BijoyLeftover({
    required this.start,
    required this.end,
    required this.text,
    required this.codePoints,
  });

  /// Index of the first leftover character in the converted string.
  final int start;

  /// Index just after the last leftover character.
  final int end;

  /// The leftover fragment.
  final String text;

  /// Code point labels for [text], such as `U+017D`.
  final List<String> codePoints;

  /// A readable form used in logs and test output.
  @override
  String toString() => 'BijoyLeftover($start:$end "$text" $codePoints)';

  /// Whether [other] is a leftover with the same span, text, and code points.
  @override
  bool operator ==(Object other) {
    if (other is! BijoyLeftover) return false;
    if (start != other.start || end != other.end || text != other.text) {
      return false;
    }
    if (codePoints.length != other.codePoints.length) return false;
    for (var i = 0; i < codePoints.length; i++) {
      if (codePoints[i] != other.codePoints[i]) return false;
    }
    return true;
  }

  /// Hash code consistent with [operator ==].
  @override
  int get hashCode => Object.hash(start, end, text, Object.hashAll(codePoints));
}

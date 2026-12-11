# bijoy2unicode

![Bijoy ANSI beside the Unicode Bangla it becomes](doc/images/before-after.png)

Pure Dart port of [bijoy2unicode](https://github.com/JehadurRE/bijoy2unicode). It converts legacy **Bijoy ANSI (SutonnyMJ)** Bangla to **Unicode** and back.

No dependencies. The same library runs on Android, iOS, Web, macOS, Windows, and Linux, including Flutter.

## Install

```yaml
dependencies:
  bijoy2unicode: ^0.1.0
```

## Convert

```dart
import 'package:bijoy2unicode/bijoy2unicode.dart';

bijoyToUnicode('Avgvi †mvbvi evsjv');
// আমার সোনার বাংলা

bijoyToUnicode('Kg©KZ©vi');
// কর্মকর্তার

unicodeToBijoy('আমার সোনার বাংলা');
// Avgvi †mvbvi evsjv

isBijoyText('evsjv'); // true
isBijoyText('Hello, world!'); // false
isBijoyText('আমার সোনার বাংলা'); // false
```

`unicodeToBijoy` picks one canonical SutonnyMJ encoding when several Bijoy keys share a Unicode string. `ÿ` and `¶` both become ক্ষ; the reverse of শিক্ষা is `wk¶v`.

## Before and after

| Bijoy ANSI | Unicode |
| --- | --- |
| `Avgvi †mvbvi evsjv` | আমার সোনার বাংলা |
| `Kg©KZ©vi` | কর্মকর্তার |
| `we¯ÍvwiZ` | বিস্তারিত |
| `wkÿv` | শিক্ষা |
| `†gvt b~iæj` | মোঃ নূরুল |
| `0123456789` | ০১২৩৪৫৬৭৮৯ |

The converter reorders pre-base kars (`ি`, `ে`, `ৈ`, and the `ো` / `ৌ` forms), moves reph (`র্`), and expands conjuncts, chandrabindu, Bangla digits, and danda (`|` → `।`).

## API

| Function | Returns | What it does |
| --- | --- | --- |
| `bijoyToUnicode(String input)` | `String` | Bijoy ANSI to Unicode Bangla. English prose in the same string is left alone. |
| `unicodeToBijoy(String input)` | `String` | Unicode Bangla to canonical Bijoy ANSI. English is left alone. |
| `isBijoyText(String input)` | `bool` | True for Bijoy ANSI, including pure ASCII spellings such as `evsjv`. False for English, European text, and Unicode Bangla. |
| `findLeftoverBijoy(String input)` | `List<BijoyLeftover>` | Unmapped Bijoy bytes still present after conversion. |

`BijoyLeftover` carries `start`, `end`, `text`, and `codePoints` (labels such as `U+017D`) in the converted string.

## Flutter

```dart
import 'package:flutter/material.dart';
import 'package:bijoy2unicode/bijoy2unicode.dart';

class BijoyPreview extends StatelessWidget {
  const BijoyPreview({super.key, required this.source});

  final String source;

  @override
  Widget build(BuildContext context) {
    final text = isBijoyText(source) ? bijoyToUnicode(source) : source;
    return Text(text);
  }
}
```

## Mixed English and Bangla

`bijoyToUnicode` converts Bijoy tokens and keeps clear English:

```dart
bijoyToUnicode('Hello Avgvi †mvbvi evsjv');
// Hello আমার সোনার বাংলা
```

A short token that is both an English word and a Bijoy syllable (`me` is সব, `is` is রং) is converted when it stands alone, and kept inside an English sentence (`Call me tomorrow` stays English). Check `isBijoyText` before converting a whole document if you need that choice made up front.

## Example

```bash
dart run example/example.dart
```

## License

[MIT](LICENSE) © 2026 Md. Jehadur Rahman Emran (JehadurRE)

Publisher: [jehadurre.me](https://jehadurre.me) · Source: [JehadurRE/bijoy2unicode-dart](https://github.com/JehadurRE/bijoy2unicode-dart)

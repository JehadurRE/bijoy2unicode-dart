import 'dart:convert';
import 'dart:io';

import 'package:bijoy2unicode/bijoy2unicode.dart';
import 'package:test/test.dart';

void main() {
  final goldens =
      (jsonDecode(File('test/goldens.json').readAsStringSync()) as List)
          .map((row) => ((row as List)[0] as String, row[1] as String))
          .toList();

  group('bijoyToUnicode matches the npm converter', () {
    for (final (input, expected) in goldens) {
      test(input.isEmpty ? '(empty)' : input, () {
        expect(bijoyToUnicode(input), expected);
      });
    }
  });

  group('kars, reph, conjuncts, digits, punctuation', () {
    test('pre-base i-kar, e-kar, oi-kar, o-kar, and ou-kar', () {
      expect(bijoyToUnicode('wK'), 'কি');
      expect(bijoyToUnicode('we'), 'বি');
      expect(bijoyToUnicode('ˆe'), 'বৈ');
      expect(bijoyToUnicode('†ev'), 'বো');
      expect(bijoyToUnicode('†eŠ'), 'বৌ');
    });

    test('reph and chandrabindu', () {
      expect(bijoyToUnicode('Kg©KZ©vi'), 'কর্মকর্তার');
      expect(bijoyToUnicode('g©'), 'র্ম');
      expect(bijoyToUnicode('K©'), 'র্ক');
      expect(bijoyToUnicode('Pvu`'), 'চাঁদ');
    });

    test('conjuncts and bangla digits', () {
      expect(bijoyToUnicode('cÖwZ'), 'প্রতি');
      expect(bijoyToUnicode('¯^v'), 'স্বা');
      expect(bijoyToUnicode('0123456789'), '০১২৩৪৫৬৭৮৯');
      expect(bijoyToUnicode('evsjv|'), 'বাংলা।');
    });
  });

  group('unicodeToBijoy round trip', () {
    const samples = [
      'আমার সোনার বাংলা',
      'কর্মকর্তার',
      'বিস্তারিত',
      'সংক্রান্ত',
      'মোঃ নূরুল',
      'রুপা',
      'শিক্ষা',
      'ক্ষমতা',
      'প্রধানমন্ত্রী',
      'কৃষিবিজ্ঞান',
      'বাংলা',
      'রেকর্ড',
      'চাঁদ',
      'কি',
      'বি',
      'বো',
      'বৌ',
      'বৈ',
      'কোর্ট',
      'সোর্স',
      'ধর্ম',
      'স্বাধীনতা',
      'বাংলাদেশ',
      'ঢাকা',
      'চট্টগ্রাম',
      'প্রতি',
      'আর',
      'আম',
      'কা',
      'সব',
      'রং',
      'সু',
      'নাম',
      '০১২৩৪৫৬৭৮৯',
    ];

    for (final sample in samples) {
      test(sample, () {
        final bijoy = unicodeToBijoy(sample);
        expect(
          bijoyToUnicode(bijoy),
          sample,
          reason: 'bijoy=$bijoy',
        );
      });
    }

    test('canonical famous sentence', () {
      expect(unicodeToBijoy('আমার সোনার বাংলা'), 'Avgvi †mvbvi evsjv');
    });

    test('npm outputs round-trip through canonical Bijoy', () {
      for (final (_, unicode) in goldens) {
        if (unicode.isEmpty) continue;
        final bijoy = unicodeToBijoy(unicode);
        expect(
          bijoyToUnicode(bijoy),
          unicode,
          reason: 'bijoy=$bijoy',
        );
      }
    });

    test('mixed English and Bangla round-trips', () {
      const mixed = 'Hello আমার সোনার বাংলা';
      expect(bijoyToUnicode(unicodeToBijoy(mixed)), mixed);
    });
  });

  group('mixed English and Bangla', () {
    test('keeps English and converts Bijoy in the same line', () {
      expect(
        bijoyToUnicode('Hello Avgvi †mvbvi evsjv'),
        'Hello আমার সোনার বাংলা',
      );
    });

    test('leaves English prose untouched', () {
      const prose = 'The quick brown fox jumps over the lazy dog.';
      expect(bijoyToUnicode(prose), prose);
      expect(bijoyToUnicode('Call me tomorrow'), 'Call me tomorrow');
      expect(bijoyToUnicode('Hello from Dhaka'), 'Hello from Dhaka');
      expect(bijoyToUnicode('Page 12'), 'Page 12');
      expect(bijoyToUnicode('Tom & Jerry'), 'Tom & Jerry');
      expect(bijoyToUnicode('https://jehadurre.me'), 'https://jehadurre.me');
      expect(bijoyToUnicode('user@example.com'), 'user@example.com');
      expect(bijoyToUnicode('x^2'), 'x^2');
    });

    test('converts a short Bijoy syllable when it stands alone', () {
      expect(bijoyToUnicode('me'), 'সব');
      expect(bijoyToUnicode('is'), 'রং');
      expect(bijoyToUnicode('the'), 'the');
    });

    test('leaves Unicode Bangla and European words unchanged', () {
      expect(bijoyToUnicode('আমার সোনার বাংলা'), 'আমার সোনার বাংলা');
      expect(bijoyToUnicode('café'), 'café');
      expect(bijoyToUnicode('naïve'), 'naïve');
      expect(bijoyToUnicode('résumé'), 'résumé');
      expect(bijoyToUnicode('œuvre'), 'œuvre');
    });
  });

  group('isBijoyText', () {
    const bijoy = [
      'Avgvi †mvbvi evsjv',
      'evsjv',
      'Kg©KZ©vi',
      'wkÿv',
      '†gvt b~iæj',
      '(†iKW©)',
      'we¯ÍvwiZ',
      'msµvšÍ',
      'iæcv',
      'ÿgZv',
      'wek¦we`¨vjq',
      'cÖavbgš¿x',
      'K…wlweÁvb',
      'bvg',
      'Hello evsjv',
      'Avgvi',
      'Av',
      '†mvbvi',
    ];

    const notBijoy = [
      '',
      'Hello',
      'Hello, world!',
      'The quick brown fox jumps over the lazy dog.',
      "It's a test — really.",
      'He said “hello”.',
      'café',
      'naïve',
      'résumé',
      'œuvre',
      '© 2024 JehadurRE',
      'Hello™',
      'Page 12',
      'HTML',
      'user@example.com',
      'https://jehadurre.me',
      'Tom & Jerry',
      'every',
      'have',
      'over',
      'Average',
      'Avatar',
      'Available',
      'OK',
      'আমার সোনার বাংলা',
      'Hello আমার',
      'x^2',
      'Hello†',
    ];

    for (final sample in bijoy) {
      test('detects $sample', () {
        expect(isBijoyText(sample), isTrue);
      });
    }

    for (final sample in notBijoy) {
      test('rejects ${sample.isEmpty ? '(empty)' : sample}', () {
        expect(isBijoyText(sample), isFalse);
      });
    }
  });

  group('findLeftoverBijoy', () {
    test('clean Bijoy and Unicode leave nothing behind', () {
      expect(findLeftoverBijoy('Avgvi †mvbvi evsjv'), isEmpty);
      expect(findLeftoverBijoy('আমার সোনার বাংলা'), isEmpty);
      expect(findLeftoverBijoy('Hello, world!'), isEmpty);
      expect(findLeftoverBijoy('He said “hello”.'), isEmpty);
    });

    test('reports an unmapped fragment and its code point', () {
      final input = 'evsjv\u017D\u017E';
      final leftovers = findLeftoverBijoy(input);
      expect(leftovers, hasLength(1));
      expect(leftovers.single.text, '\u017D\u017E');
      expect(leftovers.single.codePoints, ['U+017D', 'U+017E']);
      final converted = bijoyToUnicode(input);
      expect(leftovers.single.start, converted.indexOf('\u017D'));
      expect(
        converted.substring(leftovers.single.start, leftovers.single.end),
        leftovers.single.text,
      );
    });
  });
}

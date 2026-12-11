import 'package:bijoy2unicode/bijoy2unicode.dart';

void main() {
  const bijoy = 'Avgvi †mvbvi evsjv';
  final unicode = bijoyToUnicode(bijoy);

  print('Bijoy:   $bijoy');
  print('Unicode: $unicode');
  print('Back:    ${unicodeToBijoy(unicode)}');
  print('Is Bijoy? ${isBijoyText(bijoy)}');
  print('Is English? ${isBijoyText('Hello, world!')}');

  const mixed = 'Hello Avgvi †mvbvi evsjv';
  print('Mixed:   ${bijoyToUnicode(mixed)}');

  const broken = 'evsjv\u017D';
  print('Leftover: ${findLeftoverBijoy(broken)}');
}

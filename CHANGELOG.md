# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-12-11

### Added

- `bijoyToUnicode` converts Bijoy ANSI (SutonnyMJ) text to Unicode Bangla,
  including pre-base kars, reph, conjuncts, chandrabindu, digits, and danda.
- `unicodeToBijoy` converts Unicode Bangla back to canonical Bijoy ANSI.
- `isBijoyText` distinguishes Bijoy ANSI from English and Unicode Bangla.
- `findLeftoverBijoy` reports unmapped Bijoy bytes left after conversion.

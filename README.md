# kohangul

[![pub package](https://img.shields.io/pub/v/kohangul.svg)](https://pub.dev/packages/kohangul)
[![Dart](https://img.shields.io/badge/dart-%3E%3D3.4-blue.svg)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

A consolidated **Korean-text toolkit for Dart** — particle (josa) selection,
초성 (choseong) search, jamo disassemble/assemble, and batchim detection, in one
well-tested package.

The JS world has [`es-hangul`](https://github.com/toss/es-hangul). Dart had the
same logic scattered across several small, half-maintained packages — so you
ended up gluing three of them together. `kohangul` puts the essentials in one
place with a clean API and a real test suite.

```dart
import 'package:kohangul/kohangul.dart';

josa('사과', '이/가');            // '사과가'   ← picks 가 (no batchim)
josa('수박', '이/가');            // '수박이'   ← picks 이 (has batchim)
josa('서울', '으로/로');          // '서울로'   ← ㄹ-batchim exception

choseongIncludes('삼국지', 'ㅅㄱ'); // true      ← 초성 search
getChoseong('안녕하세요');         // 'ㅇㄴㅎㅅㅇ'

disassemble('값');               // 'ㄱㅏㅂㅅ'
assemble(['ㅇ','ㅏ','ㄴ','ㅈ','ㅏ']); // '안자'    ← handles 연음

hasBatchim('강');                // true
hasBatchim('값', only: BatchimType.double); // true
```

## Why

Most Korean string bugs are edge cases: which subject particle to attach, the
irregular ㄹ batchim in `으로/로`, splitting `ㅄ` into `ㅂㅅ`, or relinking
final consonants when you assemble jamo. Getting those right is the entire job —
so `kohangul` ships with tests for exactly those cases, not just the happy path.

Pure Dart, zero dependencies, no platform channels — works in Flutter, server,
and CLI projects alike.

## Install

```yaml
dependencies:
  kohangul: ^0.1.0
```

```dart
import 'package:kohangul/kohangul.dart';
```

## API

### Josa (particles)

`josa(word, pair)` returns the word with the correct particle appended;
`pickJosa(word, pair)` returns just the particle.

```dart
josa('책', '을/를');       // '책을'   (batchim → 을)
josa('코', '을/를');       // '코를'   (no batchim → 를)
pickJosa('카페', '으로/로'); // '로'
```

It handles the `으로/로` family ㄹ-exception and falls back to the Korean reading
of a trailing **digit or Latin letter** when the word doesn't end in Hangul:

```dart
josa('아이폰 7', '으로/로'); // '아이폰 7로'  (칠 → ㄹ)
josa('3', '이/가');         // '3이'        (삼 → ㅁ)
```

Supported pairs (see `supportedJosa`): `이/가`, `을/를`, `은/는`, `와/과`,
`이나/나`, `이란/란`, `아/야`, `이랑/랑`, `이에요/예요`, `이었/였`, `이라/라`,
`이라서/라서`, `이라고/라고`, `이여/여`, `으로/로`, `으로서/로서`, `으로써/로써`,
`으로부터/로부터`. Order within a pair doesn't matter (`'와/과'` == `'과/와'`).

### Choseong (초성) search

```dart
getChoseong('한글 검색');          // 'ㅎㄱ ㄱㅅ'  (spaces kept)
choseongIncludes('스크린샷', '스크'); // true       (query may be jamo or words)
choseongIncludes('삼국지', 'ㅅㅈ');   // false
```

### Disassemble / assemble

```dart
disassemble('읽었다');                 // 'ㅇㅣㄹㄱㅇㅓㅆㄷㅏ'
assemble([disassemble('읽었다')]);     // '읽었다'  (stable round-trip)
assemble(['ㅁ','ㅏ','ㄴ','ㅡ','ㄹ']);   // '마늘'   (연음 relink)
```

### Batchim & syllable math

```dart
hasBatchim('강');                         // true
hasBatchim('값', only: BatchimType.single); // false
getBatchim('값');                          // 'ㅄ'
decomposeSyllable('값');                   // ('ㄱ', 'ㅏ', 'ㅄ')
composeSyllable('ㄱ', 'ㅏ', 'ㅄ');          // '값'
isHangulSyllable('한');                    // true
```

### Number → Korean

The readings people get wrong by hand: Sino-Korean digit grouping (만/억) and
the native attributive forms (스무, not 스물, before a counter).

```dart
sinoKorean(1234);          // '천이백삼십사'
sinoKorean(12345);         // '일만이천삼백사십오'
sinoKorean(0);             // '영'

nativeKorean(21);          // '스물하나'   (cardinal)
nativeKoreanCounter(20);   // '스무'       → '스무 살'
nativeKoreanCounter(21);   // '스물한'     → '스물한 명'
```

## Roadmap

- [ ] `romanize()` — Revised Romanization with pronunciation rules (assimilation)
- [ ] More josa pairs and standalone English-final handling

Issues and PRs welcome.

## License

MIT © 2026 idiotlabs

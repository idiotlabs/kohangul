# kohangul

[![pub package](https://img.shields.io/pub/v/kohangul.svg)](https://pub.dev/packages/kohangul)
[![Dart](https://img.shields.io/badge/dart-%3E%3D3.4-blue.svg)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

> A consolidated Korean-text toolkit for Dart — particle (josa) selection,
> 초성 search, number-to-Hangul, jamo assemble/disassemble, and batchim
> detection, in one well-tested package.
>
> Dart를 위한 한국어 텍스트 툴킷 — 조사 자동 선택, 초성 검색, 숫자-한글 변환,
> 자모 분해/조합, 받침 판별을 잘 테스트된 패키지 하나로.

**[English](#english) · [한국어](#한국어)**

```dart
import 'package:kohangul/kohangul.dart';

josa('사과', '이/가');            // '사과가'   (no batchim → 가)
josa('수박', '이/가');            // '수박이'   (batchim → 이)
josa('서울', '으로/로');          // '서울로'   (ㄹ exception)

choseongIncludes('삼국지', 'ㅅㄱ'); // true      (초성 search)
sinoKorean(12345);               // '일만이천삼백사십오'
nativeKoreanCounter(20);         // '스무'      → '스무 살'
disassemble('값');               // 'ㄱㅏㅂㅅ'
assemble(['ㅇ', 'ㅏ', 'ㄴ', 'ㅈ', 'ㅏ']); // '안자'  (연음)
hasBatchim('강');                // true
```

---

## English

### Why

The JS world has [`es-hangul`](https://github.com/toss/es-hangul) (44k+ weekly
downloads). Dart had the same logic scattered across several small,
half-maintained packages — so you ended up gluing three of them together.
`kohangul` puts the essentials in one place with a clean API and a real test
suite.

Most Korean string bugs are edge cases: which particle to attach, the irregular
ㄹ batchim in `으로/로`, the `스무` vs `스물` distinction before a counter, the
만/억 grouping in number readings, or relinking final consonants when you
assemble jamo. `kohangul` ships with tests for exactly those cases.

Pure Dart, zero dependencies, no platform channels — works in Flutter, server,
and CLI projects alike.

### Install

```yaml
dependencies:
  kohangul: ^0.1.0
```

```dart
import 'package:kohangul/kohangul.dart';
```

### Josa (particles)

`josa(word, pair)` appends the correct particle; `pickJosa(word, pair)` returns
just the particle.

```dart
josa('책', '을/를');        // '책을'   (batchim → 을)
josa('코', '을/를');        // '코를'   (no batchim → 를)
pickJosa('카페', '으로/로'); // '로'
```

It handles the `으로/로` family ㄹ-exception and falls back to the Korean reading
of a trailing **digit or Latin letter** when the word doesn't end in Hangul:

```dart
josa('아이폰 7', '으로/로'); // '아이폰 7로'  (칠 → ㄹ)
josa('3', '이/가');         // '3이'         (삼 → ㅁ)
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

### Number → Korean

```dart
sinoKorean(1234);          // '천이백삼십사'
sinoKorean(12345);         // '일만이천삼백사십오'
sinoKorean(0);             // '영'

nativeKorean(21);          // '스물하나'   (cardinal)
nativeKoreanCounter(20);   // '스무'       → '스무 살'
nativeKoreanCounter(21);   // '스물한'     → '스물한 명'
```

### Disassemble / assemble

```dart
disassemble('읽었다');                 // 'ㅇㅣㄹㄱㅇㅓㅆㄷㅏ'
assemble([disassemble('읽었다')]);     // '읽었다'  (stable round-trip)
assemble(['ㅁ', 'ㅏ', 'ㄴ', 'ㅡ', 'ㄹ']); // '마늘'   (연음 relink)
```

### Batchim & syllable math

```dart
hasBatchim('강');                          // true
hasBatchim('값', only: BatchimType.single); // false
getBatchim('값');                           // 'ㅄ'
decomposeSyllable('값');                    // ('ㄱ', 'ㅏ', 'ㅄ')
composeSyllable('ㄱ', 'ㅏ', 'ㅄ');           // '값'
isHangulSyllable('한');                     // true
```

---

## 한국어

### 왜 만들었나

JS에는 [`es-hangul`](https://github.com/toss/es-hangul)(주간 다운로드 44k+)이
있습니다. Dart에는 같은 기능이 작고 관리가 끊긴 패키지 여러 개로 흩어져 있어,
결국 서너 개를 붙여 써야 했습니다. `kohangul`은 그 핵심을 깔끔한 API와 실제
테스트 스위트로 한 곳에 모았습니다.

한국어 문자열 버그는 대부분 엣지 케이스입니다 — 어떤 조사를 붙일지, `으로/로`의
ㄹ 받침 예외, 단위 앞 `스무`/`스물` 구분, 숫자 읽기의 만/억 자릿수, 자모를 조합할
때의 연음. `kohangul`은 바로 그 케이스들을 테스트로 보장합니다.

순수 Dart, 의존성 0, 플랫폼 채널 없음 — Flutter·서버·CLI 어디서나 동작합니다.

### 설치

```yaml
dependencies:
  kohangul: ^0.1.0
```

### 조사

`josa(단어, 쌍)`은 알맞은 조사를 붙여 반환하고, `pickJosa(단어, 쌍)`은 조사만
반환합니다. `으로/로` 계열의 ㄹ 예외와, 한글로 끝나지 않을 때 끝의 **숫자·영문**
읽음을 자동 처리합니다.

```dart
josa('수박', '이/가');      // '수박이'
josa('서울', '으로/로');    // '서울로'      (ㄹ 예외)
josa('아이폰 7', '으로/로'); // '아이폰 7로'  (칠 → ㄹ)
```

지원 쌍은 `supportedJosa`로 확인할 수 있고, 쌍 안의 순서는 무관합니다
(`'와/과'` == `'과/와'`).

### 초성 검색

```dart
getChoseong('한글 검색');          // 'ㅎㄱ ㄱㅅ'  (공백 유지)
choseongIncludes('스크린샷', '스크'); // true       (자모/단어 모두 가능)
```

### 숫자 → 한글

```dart
sinoKorean(12345);         // '일만이천삼백사십오'  (한자어)
nativeKorean(21);          // '스물하나'           (고유어)
nativeKoreanCounter(20);   // '스무'               (단위 앞 관형형: 스무 살)
```

### 자모 분해 / 조합 · 받침

```dart
disassemble('값');                       // 'ㄱㅏㅂㅅ'
assemble(['ㅁ', 'ㅏ', 'ㄴ', 'ㅡ', 'ㄹ']);  // '마늘'  (연음)
hasBatchim('강');                        // true
getBatchim('값');                        // 'ㅄ'
```

---

## Roadmap

- [ ] `romanize()` — Revised Romanization with pronunciation rules (assimilation)
- [ ] More josa pairs and standalone English-final handling

Issues and PRs welcome. 이슈와 PR 환영합니다.

## License

MIT © 2026 idiotlabs

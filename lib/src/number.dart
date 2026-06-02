/// Number-to-Korean readings.
library;

const List<String> _digits = [
  '영',
  '일',
  '이',
  '삼',
  '사',
  '오',
  '육',
  '칠',
  '팔',
  '구',
];
const List<String> _smallUnits = ['', '십', '백', '천'];
const List<String> _bigUnits = ['', '만', '억', '조', '경'];

const List<String> _nativeOnes = [
  '',
  '하나',
  '둘',
  '셋',
  '넷',
  '다섯',
  '여섯',
  '일곱',
  '여덟',
  '아홉',
];
const List<String> _nativeTens = [
  '',
  '열',
  '스물',
  '서른',
  '마흔',
  '쉰',
  '예순',
  '일흔',
  '여든',
  '아흔',
];
const List<String> _nativeOnesAttributive = [
  '',
  '한',
  '두',
  '세',
  '네',
  '다섯',
  '여섯',
  '일곱',
  '여덟',
  '아홉',
];

String _readGroup(int group) {
  // group is 1..9999.
  final buf = StringBuffer();
  final digits = [
    group ~/ 1000,
    (group ~/ 100) % 10,
    (group ~/ 10) % 10,
    group % 10,
  ];
  for (var i = 0; i < 4; i++) {
    final digit = digits[i];
    if (digit == 0) continue;
    final unitPos = 3 - i; // 3=천, 2=백, 1=십, 0=ones
    if (digit == 1 && unitPos > 0) {
      buf.write(_smallUnits[unitPos]); // 일 is omitted before 십/백/천
    } else {
      buf.write(_digits[digit]);
      buf.write(_smallUnits[unitPos]);
    }
  }
  return buf.toString();
}

/// Sino-Korean (한자어) reading of an integer: the 일·이·삼 / 십·백·천·만·억
/// system used for dates, money, phone numbers, and formal counting.
///
/// Uses the formal style where 일 is kept before the large units
/// (`일만`, `일억`) but omitted before 십/백/천.
///
/// ```dart
/// sinoKorean(0);     // '영'
/// sinoKorean(1234);  // '천이백삼십사'
/// sinoKorean(10000); // '일만'
/// sinoKorean(-5);    // '마이너스오'
/// ```
String sinoKorean(int number) {
  if (number == 0) return '영';
  if (number < 0) return '마이너스${sinoKorean(-number)}';

  final groups = <int>[];
  var n = number;
  while (n > 0) {
    groups.add(n % 10000);
    n ~/= 10000;
  }
  if (groups.length > _bigUnits.length) {
    throw ArgumentError('Number too large to read: $number');
  }

  final parts = <String>[];
  for (var i = groups.length - 1; i >= 0; i--) {
    if (groups[i] == 0) continue;
    parts.add(_readGroup(groups[i]) + _bigUnits[i]);
  }
  return parts.join();
}

/// Native-Korean (고유어) cardinal reading: 하나·둘·셋 … 아흔아홉.
///
/// Supports 1–99 (the range where native numerals are actually used); throws
/// [ArgumentError] outside it.
///
/// ```dart
/// nativeKorean(1);  // '하나'
/// nativeKorean(21); // '스물하나'
/// nativeKorean(99); // '아흔아홉'
/// ```
String nativeKorean(int number) {
  if (number < 1 || number > 99) {
    throw ArgumentError('nativeKorean supports 1-99, got $number');
  }
  return _nativeTens[number ~/ 10] + _nativeOnes[number % 10];
}

/// Native-Korean **attributive** form used before a counter (단위 명사):
/// 한 개, 두 명, 세 시, 스무 살.
///
/// Differs from [nativeKorean] in the forms 하나→한, 둘→두, 셋→세, 넷→네,
/// and 스물→스무 (only when standing alone, e.g. 20 → 스무 but 21 → 스물한).
/// Supports 1–99.
///
/// ```dart
/// nativeKoreanCounter(1);  // '한'   (한 개)
/// nativeKoreanCounter(20); // '스무'  (스무 살)
/// nativeKoreanCounter(21); // '스물한' (스물한 명)
/// ```
String nativeKoreanCounter(int number) {
  if (number < 1 || number > 99) {
    throw ArgumentError('nativeKoreanCounter supports 1-99, got $number');
  }
  final tens = number ~/ 10;
  final ones = number % 10;
  final tensPart = (tens == 2 && ones == 0) ? '스무' : _nativeTens[tens];
  return tensPart + _nativeOnesAttributive[ones];
}

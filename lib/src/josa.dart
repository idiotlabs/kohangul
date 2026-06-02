import 'hangul.dart';

/// One josa pair: ([batchimForm], [noForm]) plus whether the ㄹ-batchim
/// exception applies (the 으로/로 family).
class _Rule {
  const _Rule(this.batchimForm, this.noForm, {this.lieulIsNoBatchim = false});
  final String batchimForm;
  final String noForm;
  final bool lieulIsNoBatchim;
}

const Map<String, _Rule> _rules = {
  '이/가': _Rule('이', '가'),
  '을/를': _Rule('을', '를'),
  '은/는': _Rule('은', '는'),
  '과/와': _Rule('과', '와'),
  '와/과': _Rule('과', '와'),
  '이나/나': _Rule('이나', '나'),
  '이란/란': _Rule('이란', '란'),
  '아/야': _Rule('아', '야'),
  '이랑/랑': _Rule('이랑', '랑'),
  '이에요/예요': _Rule('이에요', '예요'),
  '이었/였': _Rule('이었', '였'),
  '이라/라': _Rule('이라', '라'),
  '이라서/라서': _Rule('이라서', '라서'),
  '이라고/라고': _Rule('이라고', '라고'),
  '이여/여': _Rule('이여', '여'),
  '으로/로': _Rule('으로', '로', lieulIsNoBatchim: true),
  '으로서/로서': _Rule('으로서', '로서', lieulIsNoBatchim: true),
  '으로써/로써': _Rule('으로써', '로써', lieulIsNoBatchim: true),
  '으로부터/로부터': _Rule('으로부터', '로부터', lieulIsNoBatchim: true),
};

/// The supported josa pair keys, e.g. `'이/가'`, `'을/를'`, `'으로/로'`.
Iterable<String> get supportedJosa => _rules.keys;

// Final-sound fallback for words ending in a digit or Latin letter, based on
// the Korean reading of that character: (hasBatchim, isRieulBatchim).
const Map<String, (bool, bool)> _nonHangulFinal = {
  '0': (true, false), // 영 (ㅇ)
  '1': (true, true), // 일 (ㄹ)
  '2': (false, false), // 이
  '3': (true, false), // 삼 (ㅁ)
  '4': (false, false), // 사
  '5': (false, false), // 오
  '6': (true, false), // 육 (ㄱ)
  '7': (true, true), // 칠 (ㄹ)
  '8': (true, true), // 팔 (ㄹ)
  '9': (false, false), // 구
  'l': (true, true), 'L': (true, true), // 엘 (ㄹ)
  'm': (true, false), 'M': (true, false), // 엠 (ㅁ)
  'n': (true, false), 'N': (true, false), // 엔 (ㄴ)
};

(bool hasBatchim, bool isRieul) _finalSound(String word) {
  if (word.isEmpty) return (false, false);
  final last = String.fromCharCode(word.runes.last);
  if (isHangulSyllable(last)) {
    final (_, _, jong) = decomposeSyllable(last);
    return (jong.isNotEmpty, jong == 'ㄹ');
  }
  return _nonHangulFinal[last] ?? (false, false);
}

/// Pick the correct josa for [word] from a [pair] like `'이/가'`, returning
/// just the particle. Throws [ArgumentError] for an unsupported pair.
///
/// ```dart
/// pickJosa('사과', '이/가') == '가';
/// pickJosa('수박', '이/가') == '이';
/// pickJosa('서울', '으로/로') == '로';   // ㄹ exception
/// ```
String pickJosa(String word, String pair) {
  final rule = _rules[pair];
  if (rule == null) {
    throw ArgumentError(
      'Unsupported josa pair "$pair". Supported: ${_rules.keys.join(', ')}.',
    );
  }
  final (hasBatchim, isRieul) = _finalSound(word);
  final useBatchimForm = rule.lieulIsNoBatchim
      ? (hasBatchim && !isRieul)
      : hasBatchim;
  return useBatchimForm ? rule.batchimForm : rule.noForm;
}

/// Append the correct josa to [word].
///
/// ```dart
/// josa('사과', '이/가') == '사과가';
/// josa('수박', '을/를') == '수박을';
/// josa('카페', '으로/로') == '카페로';
/// ```
String josa(String word, String pair) => '$word${pickJosa(word, pair)}';

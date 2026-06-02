/// Core Hangul character math: jamo tables, compose/decompose,
/// and disassemble/assemble.
library;

// 19 leading consonants (초성).
const List<String> kChoseong = [
  'ㄱ', 'ㄲ', 'ㄴ', 'ㄷ', 'ㄸ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅃ', 'ㅅ', //
  'ㅆ', 'ㅇ', 'ㅈ', 'ㅉ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ',
];

// 21 medial vowels (중성).
const List<String> kJungseong = [
  'ㅏ', 'ㅐ', 'ㅑ', 'ㅒ', 'ㅓ', 'ㅔ', 'ㅕ', 'ㅖ', 'ㅗ', 'ㅘ', 'ㅙ', //
  'ㅚ', 'ㅛ', 'ㅜ', 'ㅝ', 'ㅞ', 'ㅟ', 'ㅠ', 'ㅡ', 'ㅢ', 'ㅣ',
];

// 28 trailing consonants (종성); index 0 = no batchim.
const List<String> kJongseong = [
  '', 'ㄱ', 'ㄲ', 'ㄳ', 'ㄴ', 'ㄵ', 'ㄶ', 'ㄷ', 'ㄹ', 'ㄺ', //
  'ㄻ', 'ㄼ', 'ㄽ', 'ㄾ', 'ㄿ', 'ㅀ', 'ㅁ', 'ㅂ', 'ㅄ', 'ㅅ', //
  'ㅆ', 'ㅇ', 'ㅈ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ',
];

const int _kSyllableBase = 0xAC00; // '가'
const int _kSyllableEnd = 0xD7A3; // '힣'

// Compound vowels / final clusters split into their basic jamo.
const Map<String, String> _compoundVowelSplit = {
  'ㅘ': 'ㅗㅏ', 'ㅙ': 'ㅗㅐ', 'ㅚ': 'ㅗㅣ', 'ㅝ': 'ㅜㅓ', //
  'ㅞ': 'ㅜㅔ', 'ㅟ': 'ㅜㅣ', 'ㅢ': 'ㅡㅣ',
};

const Map<String, String> _compoundCodaSplit = {
  'ㄳ': 'ㄱㅅ', 'ㄵ': 'ㄴㅈ', 'ㄶ': 'ㄴㅎ', 'ㄺ': 'ㄹㄱ', 'ㄻ': 'ㄹㅁ', //
  'ㄼ': 'ㄹㅂ', 'ㄽ': 'ㄹㅅ', 'ㄾ': 'ㄹㅌ', 'ㄿ': 'ㄹㅍ', 'ㅀ': 'ㄹㅎ', //
  'ㅄ': 'ㅂㅅ',
};

final Map<String, String> _vowelCompose = {
  for (final e in _compoundVowelSplit.entries) e.value: e.key,
};
final Map<String, String> _codaCompose = {
  for (final e in _compoundCodaSplit.entries) e.value: e.key,
};

final Map<String, int> _choIndex = {
  for (var i = 0; i < kChoseong.length; i++) kChoseong[i]: i,
};
final Map<String, int> _jungIndex = {
  for (var i = 0; i < kJungseong.length; i++) kJungseong[i]: i,
};
final Map<String, int> _jongIndex = {
  for (var i = 1; i < kJongseong.length; i++) kJongseong[i]: i,
};

final Set<String> _vowelSet = kJungseong.toSet();

/// Whether [char] is a complete, composed Hangul syllable (가–힣).
bool isHangulSyllable(String char) {
  if (char.isEmpty) return false;
  final code = char.runes.first;
  return code >= _kSyllableBase && code <= _kSyllableEnd;
}

/// Whether [char] is a single Hangul jamo (compatibility block, consonant or
/// vowel), e.g. 'ㄱ' or 'ㅏ'.
bool isHangulJamo(String char) {
  if (char.isEmpty) return false;
  final code = char.runes.first;
  return code >= 0x3131 && code <= 0x3163;
}

bool _isVowel(String jamo) => _vowelSet.contains(jamo);
bool _isValidJong(String jamo) => _jongIndex.containsKey(jamo);

/// Decompose a syllable into (choseong, jungseong, jongseong).
/// [jongseong] is '' when there is no batchim. Throws if [char] is not a
/// syllable.
(String, String, String) decomposeSyllable(String char) {
  if (!isHangulSyllable(char)) {
    throw ArgumentError('Not a Hangul syllable: "$char"');
  }
  final code = char.runes.first - _kSyllableBase;
  final cho = code ~/ (21 * 28);
  final jung = (code % (21 * 28)) ~/ 28;
  final jong = code % 28;
  return (kChoseong[cho], kJungseong[jung], kJongseong[jong]);
}

/// Compose a syllable from jamo. [jong] may be '' or null for no batchim.
String composeSyllable(String cho, String jung, [String? jong]) {
  final ci = _choIndex[cho];
  final ji = _jungIndex[jung];
  if (ci == null) throw ArgumentError('Invalid choseong: "$cho"');
  if (ji == null) throw ArgumentError('Invalid jungseong: "$jung"');
  final ki = (jong == null || jong.isEmpty) ? 0 : (_jongIndex[jong] ?? 0);
  return String.fromCharCode(_kSyllableBase + (ci * 21 + ji) * 28 + ki);
}

/// Break text into a flat string of basic jamo. Syllables are decomposed and
/// compound vowels / final clusters are split into their parts. Non-Hangul
/// characters pass through unchanged.
///
/// ```dart
/// disassemble('값') == 'ㄱㅏㅂㅅ';
/// disassemble('와인') == 'ㅗㅏㅇㅣㄴ';
/// ```
String disassemble(String text) {
  final buf = StringBuffer();
  for (final rune in text.runes) {
    final c = String.fromCharCode(rune);
    if (isHangulSyllable(c)) {
      final (cho, jung, jong) = decomposeSyllable(c);
      buf.write(cho);
      buf.write(_compoundVowelSplit[jung] ?? jung);
      if (jong.isNotEmpty) buf.write(_compoundCodaSplit[jong] ?? jong);
    } else if (_compoundVowelSplit.containsKey(c)) {
      buf.write(_compoundVowelSplit[c]);
    } else if (_compoundCodaSplit.containsKey(c)) {
      buf.write(_compoundCodaSplit[c]);
    } else {
      buf.write(c);
    }
  }
  return buf.toString();
}

/// Combine [parts] back into composed Hangul text, applying vowel/coda
/// compounding and 연음 (resyllabification) so that round-trips with
/// [disassemble] are stable.
///
/// ```dart
/// assemble(['ㄱ', 'ㅏ', 'ㅂ', 'ㅅ']) == '값';
/// assemble(['ㅇㅏㄴ', 'ㅈㅏ']) == '안자';
/// ```
String assemble(List<String> parts) {
  final jamos = parts.map(disassemble).join();
  final result = StringBuffer();

  String? cho, jung, jong;

  void flush() {
    if (cho != null && jung != null) {
      result.write(composeSyllable(cho!, jung!, jong));
    } else if (cho != null) {
      result.write(cho);
    } else if (jung != null) {
      result.write(jung);
    }
    cho = jung = jong = null;
  }

  for (final rune in jamos.runes) {
    final c = String.fromCharCode(rune);

    if (!isHangulJamo(c)) {
      flush();
      result.write(c);
      continue;
    }

    if (!_isVowel(c)) {
      // Consonant.
      if (cho == null && jung == null) {
        cho = c;
      } else if (cho != null && jung == null) {
        flush();
        cho = c;
      } else if (jung != null && jong == null) {
        if (_isValidJong(c)) {
          jong = c;
        } else {
          flush();
          cho = c;
        }
      } else {
        final combined = _codaCompose[jong! + c];
        if (combined != null) {
          jong = combined;
        } else {
          flush();
          cho = c;
        }
      }
    } else {
      // Vowel.
      if (cho == null && jung == null) {
        flush();
        result.write(c);
      } else if (cho != null && jung == null) {
        jung = c;
      } else if (jung != null && jong == null) {
        final combined = _vowelCompose[jung! + c];
        if (combined != null) {
          jung = combined;
        } else {
          flush();
          result.write(c);
        }
      } else {
        // Full syllable + vowel -> move (part of) the coda to the next onset.
        final coda = jong!;
        final split = _compoundCodaSplit[coda];
        if (split != null) {
          jong = split[0];
          final moved = split.substring(1);
          flush();
          cho = moved;
          jung = c;
        } else {
          jong = null;
          flush();
          cho = coda;
          jung = c;
        }
      }
    }
  }
  flush();
  return result.toString();
}

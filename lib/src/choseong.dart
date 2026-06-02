import 'hangul.dart';

final Set<String> _choseongSet = kChoseong.toSet();

String _choOf(String text, {bool keepSpace = false}) {
  final buf = StringBuffer();
  for (final rune in text.runes) {
    final c = String.fromCharCode(rune);
    if (isHangulSyllable(c)) {
      final (cho, _, _) = decomposeSyllable(c);
      buf.write(cho);
    } else if (_choseongSet.contains(c)) {
      buf.write(c);
    } else if (keepSpace && c == ' ') {
      buf.write(' ');
    }
  }
  return buf.toString();
}

/// Extract the leading consonants (초성) of [text]. Whitespace is preserved;
/// other non-Hangul characters are dropped.
///
/// ```dart
/// getChoseong('사과') == 'ㅅㄱ';
/// getChoseong('한글 검색') == 'ㅎㄱ ㄱㅅ';
/// ```
String getChoseong(String text) => _choOf(text, keepSpace: true);

/// Whether [text] matches a 초성 (choseong) [search] — the core of Korean
/// initial-consonant search/autocomplete. [search] may be given as choseong
/// jamo ('ㅅㄱ') or as full words ('사과'); both are normalized.
///
/// ```dart
/// choseongIncludes('삼국지', 'ㅅㄱ') == true;   // 삼국...
/// choseongIncludes('삼국지', '소개') == false;
/// ```
bool choseongIncludes(String text, String search) {
  final needle = _choOf(search);
  if (needle.isEmpty) return false;
  return _choOf(text).contains(needle);
}

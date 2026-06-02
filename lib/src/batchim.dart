import 'hangul.dart';

/// Restricts [hasBatchim] to a kind of batchim.
enum BatchimType {
  /// A single trailing consonant (e.g. ㄱ, ㄴ, ㄲ).
  single,

  /// A consonant cluster that splits into two jamo (e.g. ㄳ, ㄵ, ㅄ).
  double,
}

const Map<String, String> _compoundCoda = {
  'ㄳ': 'ㄱㅅ', 'ㄵ': 'ㄴㅈ', 'ㄶ': 'ㄴㅎ', 'ㄺ': 'ㄹㄱ', 'ㄻ': 'ㄹㅁ', //
  'ㄼ': 'ㄹㅂ', 'ㄽ': 'ㄹㅅ', 'ㄾ': 'ㄹㅌ', 'ㄿ': 'ㄹㅍ', 'ㅀ': 'ㄹㅎ', //
  'ㅄ': 'ㅂㅅ',
};

/// The trailing consonant (받침) of the last character of [text], or '' if
/// there is none / the last character is not a Hangul syllable.
String getBatchim(String text) {
  if (text.isEmpty) return '';
  final last = String.fromCharCode(text.runes.last);
  if (!isHangulSyllable(last)) return '';
  final (_, _, jong) = decomposeSyllable(last);
  return jong;
}

/// Whether the last character of [text] has a batchim.
///
/// Pass [only] to require a [BatchimType.single] or [BatchimType.double]
/// batchim specifically.
///
/// ```dart
/// hasBatchim('강') == true;
/// hasBatchim('나') == false;
/// hasBatchim('값', only: BatchimType.double) == true;
/// hasBatchim('강', only: BatchimType.double) == false;
/// ```
bool hasBatchim(String text, {BatchimType? only}) {
  final jong = getBatchim(text);
  if (jong.isEmpty) return false;
  final isDouble = _compoundCoda.containsKey(jong);
  return switch (only) {
    BatchimType.single => !isDouble,
    BatchimType.double => isDouble,
    null => true,
  };
}

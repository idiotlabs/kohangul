/// A consolidated Korean-text toolkit for Dart: josa (particle) selection,
/// choseong (초성) search, jamo disassemble/assemble, and batchim detection.
///
/// ```dart
/// import 'package:kohangul/kohangul.dart';
///
/// josa('사과', '이/가');          // '사과가'
/// choseongIncludes('삼국지', 'ㅅㄱ'); // true
/// disassemble('값');              // 'ㄱㅏㅂㅅ'
/// assemble(['ㄱ', 'ㅏ', 'ㅂ', 'ㅅ']); // '값'
/// hasBatchim('강');               // true
/// ```
library;

export 'src/batchim.dart' show BatchimType, getBatchim, hasBatchim;
export 'src/choseong.dart' show choseongIncludes, getChoseong;
export 'src/hangul.dart'
    show
        assemble,
        composeSyllable,
        decomposeSyllable,
        disassemble,
        isHangulJamo,
        isHangulSyllable;
export 'src/josa.dart' show josa, pickJosa, supportedJosa;
export 'src/number.dart' show nativeKorean, nativeKoreanCounter, sinoKorean;

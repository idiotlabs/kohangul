import 'package:kohangul/kohangul.dart';
import 'package:test/test.dart';

void main() {
  group('getChoseong', () {
    test('extracts leading consonants', () {
      expect(getChoseong('사과'), 'ㅅㄱ');
      expect(getChoseong('안녕하세요'), 'ㅇㄴㅎㅅㅇ');
    });

    test('preserves spaces, drops other non-Hangul', () {
      expect(getChoseong('한글 검색'), 'ㅎㄱ ㄱㅅ');
      expect(getChoseong('a가b나'), 'ㄱㄴ');
    });
  });

  group('choseongIncludes', () {
    test('matches choseong jamo query', () {
      expect(choseongIncludes('삼국지', 'ㅅㄱ'), isTrue);
      expect(choseongIncludes('삼국지', 'ㄱㅈ'), isTrue);
      expect(choseongIncludes('삼국지', 'ㅅㅈ'), isFalse);
    });

    test('normalizes full-word query to choseong', () {
      expect(choseongIncludes('삼국지', '삼국'), isTrue);
      expect(choseongIncludes('삼국지', '소설'), isFalse);
      expect(choseongIncludes('스크린샷', '스크'), isTrue);
    });

    test('empty query is false', () {
      expect(choseongIncludes('삼국지', ''), isFalse);
    });
  });
}

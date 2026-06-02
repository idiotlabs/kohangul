import 'package:kohangul/kohangul.dart';
import 'package:test/test.dart';

void main() {
  group('disassemble', () {
    test('simple syllable', () {
      expect(disassemble('한'), 'ㅎㅏㄴ');
    });

    test('compound coda splits', () {
      expect(disassemble('값'), 'ㄱㅏㅂㅅ');
      expect(disassemble('닭'), 'ㄷㅏㄹㄱ');
    });

    test('compound vowel splits', () {
      expect(disassemble('와'), 'ㅇㅗㅏ');
      expect(disassemble('의'), 'ㅇㅡㅣ');
    });

    test('keeps non-Hangul', () {
      expect(disassemble('a1!'), 'a1!');
      expect(disassemble('가 나'), 'ㄱㅏ ㄴㅏ');
    });

    test('standalone compound jamo', () {
      expect(disassemble('ㅘ'), 'ㅗㅏ');
      expect(disassemble('ㄳ'), 'ㄱㅅ');
    });
  });

  group('assemble', () {
    test('basic', () {
      expect(assemble(['ㅎ', 'ㅏ', 'ㄴ']), '한');
      expect(assemble(['ㄱ', 'ㅏ', 'ㅂ', 'ㅅ']), '값');
    });

    test('compound vowel', () {
      expect(assemble(['ㄱ', 'ㅗ', 'ㅏ']), '과');
    });

    test('resyllabification (연음)', () {
      // 안 + ㅈ + ㅏ -> 앉 splits -> 안자
      expect(assemble(['ㅇ', 'ㅏ', 'ㄴ', 'ㅈ', 'ㅏ']), '안자');
      // closed syllable followed by a vowel relinks the simple coda
      expect(assemble(['ㅁ', 'ㅏ', 'ㄴ', 'ㅡ', 'ㄹ']), '마늘');
    });

    test('round-trips with disassemble', () {
      for (final word in ['값', '닭', '안녕하세요', '꿈', '와인', '읽었다']) {
        expect(assemble([disassemble(word)]), word, reason: word);
      }
    });

    test('joins word fragments', () {
      expect(assemble(['ㅇㅏㄴ', 'ㅈㅏ']), '안자');
    });

    test('passes through non-Hangul', () {
      expect(assemble(['ㅎㅏㄴ', '글5']), '한글5');
    });
  });

  group('compose / decompose', () {
    test('decompose', () {
      expect(decomposeSyllable('값'), ('ㄱ', 'ㅏ', 'ㅄ'));
      expect(decomposeSyllable('가'), ('ㄱ', 'ㅏ', ''));
    });

    test('compose', () {
      expect(composeSyllable('ㄱ', 'ㅏ', 'ㅄ'), '값');
      expect(composeSyllable('ㄱ', 'ㅏ'), '가');
    });

    test('decompose throws on non-syllable', () {
      expect(() => decomposeSyllable('a'), throwsArgumentError);
    });
  });

  group('predicates', () {
    test('isHangulSyllable', () {
      expect(isHangulSyllable('한'), isTrue);
      expect(isHangulSyllable('ㅎ'), isFalse);
      expect(isHangulSyllable('a'), isFalse);
    });

    test('isHangulJamo', () {
      expect(isHangulJamo('ㅎ'), isTrue);
      expect(isHangulJamo('ㅏ'), isTrue);
      expect(isHangulJamo('한'), isFalse);
    });
  });
}

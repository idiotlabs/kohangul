import 'package:kohangul/kohangul.dart';
import 'package:test/test.dart';

void main() {
  group('josa basic pairs', () {
    test('이/가', () {
      expect(josa('사과', '이/가'), '사과가');
      expect(josa('수박', '이/가'), '수박이');
    });

    test('을/를', () {
      expect(josa('사과', '을/를'), '사과를');
      expect(josa('수박', '을/를'), '수박을');
    });

    test('은/는', () {
      expect(josa('사과', '은/는'), '사과는');
      expect(josa('책', '은/는'), '책은');
    });

    test('와/과 (order-independent)', () {
      expect(pickJosa('사과', '와/과'), '와');
      expect(pickJosa('책', '와/과'), '과');
      expect(pickJosa('책', '과/와'), '과');
    });
  });

  group('으로/로 (ㄹ exception)', () {
    test('no batchim -> 로', () {
      expect(josa('카페', '으로/로'), '카페로');
    });

    test('ㄹ batchim -> 로', () {
      expect(josa('서울', '으로/로'), '서울로');
    });

    test('other batchim -> 으로', () {
      expect(josa('부산', '으로/로'), '부산으로');
    });

    test('family keeps the exception', () {
      expect(josa('서울', '으로서/로서'), '서울로서');
      expect(josa('집', '으로부터/로부터'), '집으로부터');
    });
  });

  group('non-Hangul finals', () {
    test('digits use sino-Korean reading', () {
      expect(josa('1', '이/가'), '1이'); // 일 -> ㄹ
      expect(josa('2', '이/가'), '2가'); // 이
      expect(josa('3', '이/가'), '3이'); // 삼 -> ㅁ
      expect(josa('아이폰 7', '으로/로'), '아이폰 7로'); // 칠 -> ㄹ
    });
  });

  group('errors', () {
    test('unsupported pair throws', () {
      expect(() => josa('사과', '이/는'), throwsArgumentError);
    });
  });
}

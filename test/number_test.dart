import 'package:kohangul/kohangul.dart';
import 'package:test/test.dart';

void main() {
  group('sinoKorean', () {
    test('zero and single digits', () {
      expect(sinoKorean(0), '영');
      expect(sinoKorean(7), '칠');
    });

    test('omits 일 before 십/백/천', () {
      expect(sinoKorean(10), '십');
      expect(sinoKorean(100), '백');
      expect(sinoKorean(1000), '천');
      expect(sinoKorean(15), '십오');
    });

    test('multi-digit', () {
      expect(sinoKorean(1234), '천이백삼십사');
      expect(sinoKorean(5678), '오천육백칠십팔');
    });

    test('big units with formal 일', () {
      expect(sinoKorean(10000), '일만');
      expect(sinoKorean(12345), '일만이천삼백사십오');
      expect(sinoKorean(100000000), '일억');
      expect(sinoKorean(100020000), '일억이만');
    });

    test('skips zero groups', () {
      expect(sinoKorean(10001), '일만일');
    });

    test('negative', () {
      expect(sinoKorean(-5), '마이너스오');
    });
  });

  group('nativeKorean', () {
    test('cardinals', () {
      expect(nativeKorean(1), '하나');
      expect(nativeKorean(10), '열');
      expect(nativeKorean(21), '스물하나');
      expect(nativeKorean(99), '아흔아홉');
    });

    test('out of range throws', () {
      expect(() => nativeKorean(0), throwsArgumentError);
      expect(() => nativeKorean(100), throwsArgumentError);
    });
  });

  group('nativeKoreanCounter', () {
    test('attributive forms', () {
      expect(nativeKoreanCounter(1), '한');
      expect(nativeKoreanCounter(2), '두');
      expect(nativeKoreanCounter(3), '세');
      expect(nativeKoreanCounter(4), '네');
      expect(nativeKoreanCounter(20), '스무');
      expect(nativeKoreanCounter(21), '스물한');
      expect(nativeKoreanCounter(22), '스물두');
    });

    test('out of range throws', () {
      expect(() => nativeKoreanCounter(0), throwsArgumentError);
    });
  });
}

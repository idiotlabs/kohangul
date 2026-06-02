import 'package:kohangul/kohangul.dart';
import 'package:test/test.dart';

void main() {
  group('hasBatchim', () {
    test('basic', () {
      expect(hasBatchim('강'), isTrue);
      expect(hasBatchim('나'), isFalse);
      expect(hasBatchim('서울'), isTrue);
      expect(hasBatchim('사과'), isFalse);
    });

    test('only single', () {
      expect(hasBatchim('강', only: BatchimType.single), isTrue);
      expect(hasBatchim('값', only: BatchimType.single), isFalse);
    });

    test('only double', () {
      expect(hasBatchim('값', only: BatchimType.double), isTrue);
      expect(hasBatchim('강', only: BatchimType.double), isFalse);
    });

    test('non-Hangul / empty', () {
      expect(hasBatchim('a'), isFalse);
      expect(hasBatchim(''), isFalse);
    });
  });

  group('getBatchim', () {
    test('returns the trailing consonant', () {
      expect(getBatchim('강'), 'ㅇ');
      expect(getBatchim('값'), 'ㅄ');
      expect(getBatchim('나'), '');
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:Ampere/core/utils/formatters.dart';
import 'package:Ampere/core/utils/number_parser.dart';

void main() {
  group('formatEgp', () {
    test('formats piasters as pounds with two decimals', () {
      expect(formatEgp(0), '0.00');
      expect(formatEgp(5), '0.05');
      expect(formatEgp(68), '0.68');
      expect(formatEgp(3400), '34.00');
      expect(formatEgp(110085), '1,100.85');
      expect(formatEgp(289289), '2,892.89');
      expect(formatEgp(123456789), '1,234,567.89');
    });

    test('handles negative amounts', () {
      expect(formatEgp(-150), '-1.50');
    });
  });

  group('formatKwh', () {
    test('adds thousands separators', () {
      expect(formatKwh(7), '7');
      expect(formatKwh(999), '999');
      expect(formatKwh(1000), '1,000');
      expect(formatKwh(1234567), '1,234,567');
    });
  });

  test('formatAveragePrice shows pounds with two decimals', () {
    expect(formatAveragePrice(77), '0.77');
    expect(formatAveragePrice(68), '0.68');
    expect(formatAveragePrice(250), '2.50');
  });

  group('parseWholeNumber', () {
    test('parses Western digits', () {
      expect(parseWholeNumber('250'), 250);
      expect(parseWholeNumber('0'), 0);
    });

    test('parses Arabic-Indic digits', () {
      expect(parseWholeNumber('٢٥٠'), 250);
      expect(parseWholeNumber('١٢٣4'), 1234);
    });

    test('ignores thousands separators and spaces', () {
      expect(parseWholeNumber('1,250'), 1250);
      expect(parseWholeNumber('1 250'), 1250);
    });

    test('returns null for empty or invalid input', () {
      expect(parseWholeNumber(''), isNull);
      expect(parseWholeNumber('abc'), isNull);
      expect(parseWholeNumber('12.5'), isNull);
      expect(parseWholeNumber('-5'), isNull);
    });

    test('returns null for numbers longer than seven digits', () {
      expect(parseWholeNumber('12345678'), isNull);
      expect(parseWholeNumber('9999999'), 9999999);
    });
  });
}

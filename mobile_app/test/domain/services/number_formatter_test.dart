import 'package:flutter_test/flutter_test.dart';
import 'package:stocktaking_app/domain/services/number_formatter.dart';

void main() {
  group('NumberFormatter.parse', () {
    test(
      'parses integers, decimals, comma separators, and negative values',
      () {
        expect(NumberFormatter.parse('33'), 33.0);
        expect(NumberFormatter.parse('36,5'), 36.5);
        expect(NumberFormatter.parse('  -40.25  '), -40.25);
        expect(NumberFormatter.parse('0'), 0.0);
      },
    );

    test('returns null for empty, non-numeric, or non-finite input', () {
      expect(NumberFormatter.parse(''), isNull);
      expect(NumberFormatter.parse('   '), isNull);
      expect(NumberFormatter.parse('abc'), isNull);
      expect(NumberFormatter.parse('12.3.4'), isNull);
      expect(NumberFormatter.parse('NaN'), isNull);
      expect(NumberFormatter.parse('Infinity'), isNull);
    });
  });

  group('NumberFormatter.format', () {
    test('removes trailing zeros and trailing decimal points', () {
      expect(NumberFormatter.format(212.0), '212');
      expect(NumberFormatter.format(91.4), '91.4');
      expect(NumberFormatter.format(2.2046226, maxDecimals: 4), '2.2046');
      expect(NumberFormatter.format(1.5000), '1.5');
    });

    test('normalizes negative zero and tiny floating-point noise to 0', () {
      expect(NumberFormatter.format(-0.0), '0');
      expect(NumberFormatter.format(-1e-12), '0');
      expect(NumberFormatter.format(1e-12), '0');
    });

    test('returns empty string for non-finite values', () {
      expect(NumberFormatter.format(double.nan), '');
      expect(NumberFormatter.format(double.infinity), '');
    });
  });
}

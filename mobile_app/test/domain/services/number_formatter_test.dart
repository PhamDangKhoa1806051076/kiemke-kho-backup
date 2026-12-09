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
    test('preserves negative sign on -0', () {
      final double? parsed = NumberFormatter.parse('-0');
      expect(parsed, isNotNull);
      expect(parsed!.isNegative, isTrue);
    });
  });

  group('NumberFormatter.format', () {
    test('removes trailing zeros and trailing decimal points', () {
      expect(NumberFormatter.format(212.0), '212');
      expect(NumberFormatter.format(91.4), '91.4');
      expect(NumberFormatter.format(2.2046226, maxDecimals: 4), '2.2046');
      expect(NumberFormatter.format(1.5000), '1.5');
      expect(NumberFormatter.format(0.5555555555555556), '0.5556');
    });

    test('normalizes negative zero to 0', () {
      expect(NumberFormatter.format(-0.0), '0');
      expect(NumberFormatter.format(0.0), '0');
    });

    test(
      'preserves significant digits for small numbers without rounding to 0',
      () {
        expect(NumberFormatter.format(1e-6), '0.000001');
        expect(NumberFormatter.format(4.9e-5), '0.000049');
        expect(NumberFormatter.format(1e-5), '0.00001');
        expect(NumberFormatter.format(-1e-6), '-0.000001');
        expect(NumberFormatter.format(1e-12), '1e-12');
        expect(NumberFormatter.format(-1e-12), '-1e-12');
        expect(NumberFormatter.format(1.5e-15), '1.5e-15');
      },
    );

    test(
      'preserves exponent digits when formatting large scientific numbers',
      () {
        expect(NumberFormatter.format(1.5e30), '1.5e+30');
        expect(NumberFormatter.format(1.25e100), '1.25e+100');
        expect(NumberFormatter.format(1e30), '1e+30');
        expect(NumberFormatter.format(-1.5e30), '-1.5e+30');
        expect(NumberFormatter.format(1e21), '1e+21');
      },
    );

    test('returns empty string for non-finite values', () {
      expect(NumberFormatter.format(double.nan), '');
      expect(NumberFormatter.format(double.infinity), '');
      expect(NumberFormatter.format(double.negativeInfinity), '');
    });
  });

  group('NumberFormatter.formatExact', () {
    test('preserves full input precision for restoration', () {
      expect(NumberFormatter.formatExact(1.23456), '1.23456');
      expect(NumberFormatter.formatExact(0.00001), '0.00001');
      expect(NumberFormatter.formatExact(1e-6), '0.000001');
      expect(NumberFormatter.formatExact(10.0), '10');
      expect(NumberFormatter.formatExact(-0.0), '0');
      expect(NumberFormatter.formatExact(1.5e30), '1.5e+30');
      expect(NumberFormatter.formatExact(double.nan), '');
      expect(NumberFormatter.formatExact(double.infinity), '');
    });
  });
}

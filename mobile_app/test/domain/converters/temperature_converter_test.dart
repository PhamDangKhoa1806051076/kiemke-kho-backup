import 'package:flutter_test/flutter_test.dart';
import 'package:stocktaking_app/domain/converters/mass_units.dart';
import 'package:stocktaking_app/domain/converters/temperature_converter.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';

void main() {
  group('TemperatureConverter', () {
    const TemperatureConverter converter = TemperatureConverter();

    test('converts Celsius and Fahrenheit accurately in both directions', () {
      final ConversionOutcome cToF = converter.convert(
        value: 33,
        from: TemperatureUnits.celsius,
        to: TemperatureUnits.fahrenheit,
      );
      expect(cToF, isA<ConversionSuccess>());
      final ConversionSuccess successC = cToF as ConversionSuccess;
      expect(successC.outputValue, closeTo(91.4, 1e-9));
      expect(successC.formula, '°F = °C × 1.8 + 32');

      final ConversionOutcome fToC = converter.convert(
        value: 212,
        from: TemperatureUnits.fahrenheit,
        to: TemperatureUnits.celsius,
      );
      expect(fToC, isA<ConversionSuccess>());
      expect((fToC as ConversionSuccess).outputValue, closeTo(100.0, 1e-9));

      final ConversionOutcome samePoint = converter.convert(
        value: -40,
        from: TemperatureUnits.celsius,
        to: TemperatureUnits.fahrenheit,
      );
      expect(
        (samePoint as ConversionSuccess).outputValue,
        closeTo(-40.0, 1e-9),
      );
    });

    test('converts to and from Kelvin including exact absolute zero', () {
      final ConversionOutcome exactZeroC = converter.convert(
        value: -273.15,
        from: TemperatureUnits.celsius,
        to: TemperatureUnits.kelvin,
      );
      expect(exactZeroC, isA<ConversionSuccess>());
      expect((exactZeroC as ConversionSuccess).outputValue, closeTo(0.0, 1e-9));

      final ConversionOutcome exactZeroF = converter.convert(
        value: -459.67,
        from: TemperatureUnits.fahrenheit,
        to: TemperatureUnits.kelvin,
      );
      expect(exactZeroF, isA<ConversionSuccess>());
      expect((exactZeroF as ConversionSuccess).outputValue, closeTo(0.0, 1e-9));

      final ConversionOutcome kToF = converter.convert(
        value: 273.15,
        from: TemperatureUnits.kelvin,
        to: TemperatureUnits.fahrenheit,
      );
      expect(kToF, isA<ConversionSuccess>());
      expect((kToF as ConversionSuccess).outputValue, closeTo(32.0, 1e-9));
    });

    test('returns original value when from and to units are identical', () {
      final ConversionOutcome outcome = converter.convert(
        value: 25,
        from: TemperatureUnits.celsius,
        to: TemperatureUnits.celsius,
      );
      expect(outcome, isA<ConversionSuccess>());
      expect((outcome as ConversionSuccess).outputValue, 25);
      expect(outcome.formula, '°C = °C');

      final ConversionOutcome extremeIdentity = converter.convert(
        value: 1e308,
        from: TemperatureUnits.fahrenheit,
        to: TemperatureUnits.fahrenheit,
      );
      expect(extremeIdentity, isA<ConversionSuccess>());
      expect((extremeIdentity as ConversionSuccess).outputValue, 1e308);
    });

    test('rejects temperatures below absolute zero', () {
      final ConversionOutcome belowC = converter.convert(
        value: -273.16,
        from: TemperatureUnits.celsius,
        to: TemperatureUnits.fahrenheit,
      );
      expect(belowC, isA<ConversionFailure>());
      expect(
        (belowC as ConversionFailure).errorType,
        ConversionErrorType.belowAbsoluteZero,
      );

      final ConversionOutcome belowF = converter.convert(
        value: -459.68,
        from: TemperatureUnits.fahrenheit,
        to: TemperatureUnits.celsius,
      );
      expect(belowF, isA<ConversionFailure>());
      expect(
        (belowF as ConversionFailure).errorType,
        ConversionErrorType.belowAbsoluteZero,
      );

      final ConversionOutcome belowK = converter.convert(
        value: -0.01,
        from: TemperatureUnits.kelvin,
        to: TemperatureUnits.celsius,
      );
      expect(belowK, isA<ConversionFailure>());
      expect(
        (belowK as ConversionFailure).errorType,
        ConversionErrorType.belowAbsoluteZero,
      );

      final ConversionOutcome tinyNegativeK = converter.convert(
        value: -5e-10,
        from: TemperatureUnits.kelvin,
        to: TemperatureUnits.celsius,
      );
      expect(tinyNegativeK, isA<ConversionFailure>());
      expect(
        (tinyNegativeK as ConversionFailure).errorType,
        ConversionErrorType.belowAbsoluteZero,
      );
    });

    test('rejects overflow when converted temperature is non-finite', () {
      final ConversionOutcome cToFOverflow = converter.convert(
        value: 1e308,
        from: TemperatureUnits.celsius,
        to: TemperatureUnits.fahrenheit,
      );
      expect(cToFOverflow, isA<ConversionFailure>());
      final ConversionFailure failure = cToFOverflow as ConversionFailure;
      expect(failure.errorType, ConversionErrorType.overflow);
      expect(failure.message, isNotEmpty);

      final ConversionOutcome kToFOverflow = converter.convert(
        value: 1e308,
        from: TemperatureUnits.kelvin,
        to: TemperatureUnits.fahrenheit,
      );
      expect(kToFOverflow, isA<ConversionFailure>());
      expect(
        (kToFOverflow as ConversionFailure).errorType,
        ConversionErrorType.overflow,
      );
    });

    test('rejects non-finite values and unsupported units', () {
      final ConversionOutcome nanResult = converter.convert(
        value: double.nan,
        from: TemperatureUnits.celsius,
        to: TemperatureUnits.fahrenheit,
      );
      expect(
        (nanResult as ConversionFailure).errorType,
        ConversionErrorType.invalidNumber,
      );

      final ConversionOutcome wrongUnit = converter.convert(
        value: 10,
        from: MassUnits.kilogram,
        to: TemperatureUnits.celsius,
      );
      expect(
        (wrongUnit as ConversionFailure).errorType,
        ConversionErrorType.unsupportedUnit,
      );
    });
  });
}

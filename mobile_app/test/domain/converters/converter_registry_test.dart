import 'package:flutter_test/flutter_test.dart';
import 'package:stocktaking_app/domain/converters/converter_registry.dart';
import 'package:stocktaking_app/domain/converters/length_units.dart';
import 'package:stocktaking_app/domain/converters/temperature_converter.dart';
import 'package:stocktaking_app/domain/converters/unit_converter.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';

void main() {
  group('ConverterRegistry', () {
    late ConverterRegistry registry;

    setUp(() {
      registry = ConverterRegistry.standard();
    });

    test('registers temperature, mass, and length converters by default', () {
      expect(registry.categories, const <UnitCategory>[
        UnitCategory.temperature,
        UnitCategory.mass,
        UnitCategory.length,
      ]);
      expect(
        registry.converterFor(UnitCategory.temperature).category,
        UnitCategory.temperature,
      );
      expect(
        registry.converterFor(UnitCategory.mass).category,
        UnitCategory.mass,
      );
      expect(
        registry.converterFor(UnitCategory.length).category,
        UnitCategory.length,
      );
      expect(identical(registry.categories, registry.categories), isTrue);
      expect(
        () => registry.categories.add(UnitCategory.temperature),
        throwsUnsupportedError,
      );
    });

    test('parses raw text input and delegates conversion cleanly', () {
      final ConversionOutcome success = registry.convertText(
        category: UnitCategory.temperature,
        rawInput: '36,5',
        from: TemperatureUnits.celsius,
        to: TemperatureUnits.fahrenheit,
      );
      expect(success, isA<ConversionSuccess>());
      expect((success as ConversionSuccess).outputValue, closeTo(97.7, 1e-9));

      final ConversionOutcome invalidText = registry.convertText(
        category: UnitCategory.length,
        rawInput: 'abc',
        from: LengthUnits.meter,
        to: LengthUnits.centimeter,
      );
      expect(
        (invalidText as ConversionFailure).errorType,
        ConversionErrorType.invalidNumber,
      );

      final ConversionOutcome outOfBounds = registry.convertText(
        category: UnitCategory.temperature,
        rawInput: '-300',
        from: TemperatureUnits.celsius,
        to: TemperatureUnits.kelvin,
      );
      expect(
        (outOfBounds as ConversionFailure).errorType,
        ConversionErrorType.belowAbsoluteZero,
      );
    });

    test('rejects duplicate categories and missing category lookups', () {
      expect(
        () => ConverterRegistry(
          converters: const <UnitConverter>[
            TemperatureConverter(),
            TemperatureConverter(),
          ],
        ),
        throwsArgumentError,
      );

      final ConverterRegistry partialRegistry = ConverterRegistry(
        converters: const <UnitConverter>[TemperatureConverter()],
      );
      expect(
        () => partialRegistry.converterFor(UnitCategory.mass),
        throwsArgumentError,
      );
    });
  });
}

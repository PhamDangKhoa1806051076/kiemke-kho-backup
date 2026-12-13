import 'package:flutter_test/flutter_test.dart';
import 'package:stocktaking_app/domain/converters/area_units.dart';
import 'package:stocktaking_app/domain/converters/converter_registry.dart';
import 'package:stocktaking_app/domain/converters/length_units.dart';
import 'package:stocktaking_app/domain/converters/temperature_converter.dart';
import 'package:stocktaking_app/domain/converters/unit_converter.dart';
import 'package:stocktaking_app/domain/converters/volume_units.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';

void main() {
  group('ConverterRegistry', () {
    late ConverterRegistry registry;

    setUp(() {
      registry = ConverterRegistry.standard();
    });

    test('registers all five standard unit categories by default', () {
      expect(registry.categories, const <UnitCategory>[
        UnitCategory.temperature,
        UnitCategory.mass,
        UnitCategory.length,
        UnitCategory.area,
        UnitCategory.volume,
      ]);
      for (final UnitCategory category in registry.categories) {
        expect(registry.converterFor(category).category, category);
      }
      expect(identical(registry.categories, registry.categories), isTrue);
      expect(
        () => registry.categories.add(UnitCategory.temperature),
        throwsUnsupportedError,
      );
    });

    test('computes conversions to all other units in a category cleanly', () {
      final List<ConversionSuccess> areaResults = registry.convertToOtherUnits(
        category: UnitCategory.area,
        value: 1,
        from: AreaUnits.squareMeter,
        excludeUnit: AreaUnits.squareCentimeter,
      );
      expect(areaResults.map((ConversionSuccess item) => item.toUnit), <Object>[
        AreaUnits.hectare,
        AreaUnits.squareKilometer,
      ]);
      expect(areaResults[0].outputValue, closeTo(0.0001, 1e-12));
      expect(areaResults[1].outputValue, closeTo(0.000001, 1e-12));

      final List<ConversionSuccess> volumeResults = registry
          .convertToOtherUnits(
            category: UnitCategory.volume,
            value: 1,
            from: VolumeUnits.liter,
            excludeUnit: VolumeUnits.milliliter,
          );
      expect(
        volumeResults.map((ConversionSuccess item) => item.toUnit),
        <Object>[VolumeUnits.cubicMeter, VolumeUnits.gallon],
      );
      expect(volumeResults[0].outputValue, closeTo(0.001, 1e-12));
      expect(volumeResults[1].outputValue, closeTo(0.264172052, 1e-8));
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

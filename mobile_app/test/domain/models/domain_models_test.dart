import 'package:flutter_test/flutter_test.dart';
import 'package:stocktaking_app/domain/converters/length_units.dart';
import 'package:stocktaking_app/domain/converters/temperature_converter.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';

void main() {
  group('Domain value models', () {
    test('MeasurementUnit compares by id and category and formats toString', () {
      const MeasurementUnit celsiusCopy = MeasurementUnit(
        id: 'celsius',
        name: 'Celsius',
        symbol: '°C',
        category: UnitCategory.temperature,
      );

      expect(celsiusCopy, equals(TemperatureUnits.celsius));
      expect(celsiusCopy.hashCode, TemperatureUnits.celsius.hashCode);
      expect(celsiusCopy, isNot(equals(LengthUnits.meter)));
      expect(TemperatureUnits.celsius.toString(), 'Độ C (°C)');
    });

    test('QuickPreset supports value equality and hashCode', () {
      const QuickPreset first = QuickPreset(
        id: 'boiling',
        label: 'Nước sôi',
        value: 100,
        unit: TemperatureUnits.celsius,
      );
      const QuickPreset second = QuickPreset(
        id: 'boiling',
        label: 'Nước sôi',
        value: 100,
        unit: TemperatureUnits.celsius,
      );

      expect(first, equals(second));
      expect(first.hashCode, second.hashCode);
    });

    test('ConversionHistoryEntry detects finite vs non-finite values', () {
      final ConversionHistoryEntry valid = ConversionHistoryEntry(
        category: UnitCategory.temperature,
        inputValue: 0,
        fromUnit: TemperatureUnits.celsius,
        outputValue: 32,
        toUnit: TemperatureUnits.fahrenheit,
        timestamp: DateTime(2026, 12, 13, 21, 0),
        rawInput: '0',
      );
      final ConversionHistoryEntry invalid = ConversionHistoryEntry(
        category: UnitCategory.temperature,
        inputValue: double.nan,
        fromUnit: TemperatureUnits.celsius,
        outputValue: double.infinity,
        toUnit: TemperatureUnits.fahrenheit,
        timestamp: DateTime(2026, 12, 13, 21, 0),
      );

      expect(valid.hasFiniteValues, isTrue);
      expect(invalid.hasFiniteValues, isFalse);
    });
  });
}

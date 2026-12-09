import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stocktaking_app/data/repositories/preferences_repository.dart';
import 'package:stocktaking_app/domain/converters/converter_registry.dart';
import 'package:stocktaking_app/domain/converters/mass_units.dart';
import 'package:stocktaking_app/domain/converters/temperature_converter.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';

void main() {
  group('SharedPreferencesRepository', () {
    late ConverterRegistry registry;

    setUp(() {
      registry = ConverterRegistry.standard();
    });

    test(
      'persists and restores conversion history entries accurately',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final SharedPreferencesRepository repo = SharedPreferencesRepository(
          preferences: prefs,
          registry: registry,
        );

        final List<ConversionHistoryEntry> entries = <ConversionHistoryEntry>[
          ConversionHistoryEntry(
            category: UnitCategory.temperature,
            inputValue: 37,
            fromUnit: TemperatureUnits.celsius,
            outputValue: 98.6,
            toUnit: TemperatureUnits.fahrenheit,
            timestamp: DateTime(2026, 12, 8, 10, 30),
          ),
          ConversionHistoryEntry(
            category: UnitCategory.mass,
            inputValue: 2,
            fromUnit: MassUnits.kilogram,
            outputValue: 2000,
            toUnit: MassUnits.gram,
            timestamp: DateTime(2026, 12, 8, 10, 35),
          ),
        ];

        await repo.saveHistory(entries);
        final List<ConversionHistoryEntry> loaded = await repo.loadHistory();
        expect(loaded, equals(entries));
      },
    );

    test('skips malformed persisted entries without throwing', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'conversion_history_v1': <String>[
          '{not valid json',
          '{"category":"unknown"}',
          '{"category":"temperature","inputValue":0,"fromUnitId":"celsius","outputValue":32,"toUnitId":"fahrenheit","timestamp":"2026-12-08T10:00:00.000"}',
        ],
      });
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final SharedPreferencesRepository repo = SharedPreferencesRepository(
        preferences: prefs,
        registry: registry,
      );

      final List<ConversionHistoryEntry> loaded = await repo.loadHistory();
      expect(loaded.length, 1);
      expect(loaded.first.outputValue, 32);
    });

    test('persists and loads theme preference', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final SharedPreferencesRepository repo = SharedPreferencesRepository(
        preferences: prefs,
        registry: registry,
      );

      expect(await repo.loadIsDarkMode(), isNull);
      await repo.saveIsDarkMode(true);
      expect(await repo.loadIsDarkMode(), isTrue);
      await repo.saveIsDarkMode(false);
      expect(await repo.loadIsDarkMode(), isFalse);
    });
  });
}

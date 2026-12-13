import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stocktaking_app/data/repositories/preferences_repository.dart';
import 'package:stocktaking_app/domain/converters/area_units.dart';
import 'package:stocktaking_app/domain/converters/converter_registry.dart';
import 'package:stocktaking_app/domain/converters/mass_units.dart';
import 'package:stocktaking_app/domain/converters/temperature_converter.dart';
import 'package:stocktaking_app/domain/converters/volume_units.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/converter_selection.dart';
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

    test(
      'persists rawInput and remains backward compatible with legacy JSON',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'conversion_history_v1': <String>[
            '{"category":"mass","inputValue":1.23456,"fromUnitId":"kilogram","outputValue":1234.56,"toUnitId":"gram","timestamp":"2026-12-08T10:00:00.000"}',
          ],
        });
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final SharedPreferencesRepository repo = SharedPreferencesRepository(
          preferences: prefs,
          registry: registry,
        );

        final List<ConversionHistoryEntry> legacyLoaded = await repo
            .loadHistory();
        expect(legacyLoaded.length, 1);
        expect(legacyLoaded.first.inputValue, 1.23456);
        expect(legacyLoaded.first.outputValue, 1234.56);
        expect(legacyLoaded.first.rawInput, isNull);

        final ConversionHistoryEntry preciseEntry = ConversionHistoryEntry(
          category: UnitCategory.mass,
          inputValue: 0.00001,
          fromUnit: MassUnits.kilogram,
          outputValue: 0.01,
          toUnit: MassUnits.gram,
          timestamp: DateTime(2026, 12, 8, 11, 0),
          rawInput: '0.00001',
        );
        await repo.saveHistory(<ConversionHistoryEntry>[preciseEntry]);

        final List<ConversionHistoryEntry> reloaded = await repo.loadHistory();
        expect(reloaded, equals(<ConversionHistoryEntry>[preciseEntry]));
      },
    );

    test('skips non-finite entries on save without throwing JsonUnsupportedObjectError', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final SharedPreferencesRepository repo = SharedPreferencesRepository(
        preferences: prefs,
        registry: registry,
      );

      final ConversionHistoryEntry validEntry = ConversionHistoryEntry(
        category: UnitCategory.temperature,
        inputValue: 100,
        fromUnit: TemperatureUnits.celsius,
        outputValue: 212,
        toUnit: TemperatureUnits.fahrenheit,
        timestamp: DateTime(2026, 12, 8, 12, 0),
        rawInput: '100',
      );
      final ConversionHistoryEntry infiniteEntry = ConversionHistoryEntry(
        category: UnitCategory.temperature,
        inputValue: 1e308,
        fromUnit: TemperatureUnits.celsius,
        outputValue: double.infinity,
        toUnit: TemperatureUnits.fahrenheit,
        timestamp: DateTime(2026, 12, 8, 12, 1),
      );
      final ConversionHistoryEntry nanEntry = ConversionHistoryEntry(
        category: UnitCategory.mass,
        inputValue: double.nan,
        fromUnit: MassUnits.kilogram,
        outputValue: double.nan,
        toUnit: MassUnits.gram,
        timestamp: DateTime(2026, 12, 8, 12, 2),
      );

      await expectLater(
        repo.saveHistory(<ConversionHistoryEntry>[
          infiniteEntry,
          validEntry,
          nanEntry,
        ]),
        completes,
      );

      final List<ConversionHistoryEntry> loaded = await repo.loadHistory();
      expect(loaded, equals(<ConversionHistoryEntry>[validEntry]));
    });

    test('handles corrupt SharedPreferences types and unregistered categories safely', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'is_dark_mode_v1': 'corrupt_string_not_bool',
        'conversion_history_v1': 'corrupt_string_not_list',
      });
      SharedPreferences prefs = await SharedPreferences.getInstance();
      SharedPreferencesRepository repo = SharedPreferencesRepository(
        preferences: prefs,
        registry: registry,
      );

      expect(await repo.loadIsDarkMode(), isNull);
      expect(await repo.loadHistory(), isEmpty);

      // Category exists in enum ('mass') but is missing from partial registry -> ArgumentError caught.
      SharedPreferences.setMockInitialValues(<String, Object>{
        'conversion_history_v1': <String>[
          '{"category":"mass","inputValue":1,"fromUnitId":"kilogram","outputValue":1000,"toUnitId":"gram","timestamp":"2026-12-08T10:00:00.000"}',
          '{"category":"temperature","inputValue":"bad_num","fromUnitId":"celsius","outputValue":32,"toUnitId":"fahrenheit","timestamp":"2026-12-08T10:00:00.000"}',
          '{"category":"temperature","inputValue":0,"fromUnitId":"celsius","outputValue":32,"toUnitId":"fahrenheit","timestamp":"2026-12-08T10:00:00.000"}',
        ],
      });
      prefs = await SharedPreferences.getInstance();
      final ConverterRegistry partialRegistry = ConverterRegistry(
        converters: const <TemperatureConverter>[TemperatureConverter()],
      );
      repo = SharedPreferencesRepository(
        preferences: prefs,
        registry: partialRegistry,
      );

      final List<ConversionHistoryEntry> loaded = await repo.loadHistory();
      expect(loaded.length, 1);
      expect(loaded.first.category, UnitCategory.temperature);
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

    test(
      'persists, loads, and safely handles corrupt language preferences',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'app_language_code_v1': 123,
        });
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final SharedPreferencesRepository repo = SharedPreferencesRepository(
          preferences: prefs,
          registry: registry,
        );

        expect(await repo.loadLanguageCode(), isNull);

        await repo.saveLanguageCode('en');
        expect(await repo.loadLanguageCode(), 'en');

        await repo.saveLanguageCode('vi');
        expect(await repo.loadLanguageCode(), 'vi');
      },
    );

    test(
      'persists pinned history flag and defaults legacy entries to unpinned',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'conversion_history_v1': <String>[
            '{"category":"mass","inputValue":1,"fromUnitId":"kilogram","outputValue":1000,"toUnitId":"gram","timestamp":"2026-12-08T10:00:00.000"}',
          ],
        });
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final SharedPreferencesRepository repo = SharedPreferencesRepository(
          preferences: prefs,
          registry: registry,
        );

        final List<ConversionHistoryEntry> legacy = await repo.loadHistory();
        expect(legacy.single.isPinned, isFalse);

        final ConversionHistoryEntry pinnedEntry = legacy.single.copyWith(
          isPinned: true,
        );
        await repo.saveHistory(<ConversionHistoryEntry>[pinnedEntry]);

        final List<ConversionHistoryEntry> reloaded = await repo.loadHistory();
        expect(reloaded.single.isPinned, isTrue);
      },
    );

    test(
      'persists and validates converter selection across categories',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        SharedPreferences prefs = await SharedPreferences.getInstance();
        SharedPreferencesRepository repo = SharedPreferencesRepository(
          preferences: prefs,
          registry: registry,
        );

        expect(await repo.loadSelection(), isNull);

        const ConverterSelection selection = ConverterSelection(
          category: UnitCategory.volume,
          fromUnit: VolumeUnits.cubicMeter,
          toUnit: VolumeUnits.liter,
        );
        await repo.saveSelection(selection);
        expect(await repo.loadSelection(), selection);

        // Corrupt / cross-category / identical unit selections return null safely.
        for (final Object corruptPayload in <Object>[
          123,
          '{bad json',
          '{"category":"unknown","fromUnitId":"liter","toUnitId":"milliliter"}',
          '{"category":"area","fromUnitId":"liter","toUnitId":"squareMeter"}',
          '{"category":"area","fromUnitId":"squareMeter","toUnitId":"squareMeter"}',
        ]) {
          SharedPreferences.setMockInitialValues(<String, Object>{
            'converter_selection_v1': corruptPayload,
          });
          prefs = await SharedPreferences.getInstance();
          repo = SharedPreferencesRepository(
            preferences: prefs,
            registry: registry,
          );
          expect(await repo.loadSelection(), isNull);
        }

        const ConverterSelection areaSelection = ConverterSelection(
          category: UnitCategory.area,
          fromUnit: AreaUnits.hectare,
          toUnit: AreaUnits.squareMeter,
        );
        await repo.saveSelection(areaSelection);
        expect(await repo.loadSelection(), areaSelection);
      },
    );
  });
}

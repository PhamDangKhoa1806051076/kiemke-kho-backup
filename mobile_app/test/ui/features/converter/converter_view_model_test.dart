import 'package:flutter_test/flutter_test.dart';
import 'package:stocktaking_app/data/repositories/preferences_repository.dart';
import 'package:stocktaking_app/domain/converters/area_units.dart';
import 'package:stocktaking_app/domain/converters/converter_registry.dart';
import 'package:stocktaking_app/domain/converters/length_units.dart';
import 'package:stocktaking_app/domain/converters/mass_units.dart';
import 'package:stocktaking_app/domain/converters/temperature_converter.dart';
import 'package:stocktaking_app/domain/converters/volume_units.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';
import 'package:stocktaking_app/ui/features/converter/view_models/converter_view_model.dart';

final class _InMemoryHistoryRepository implements ConversionHistoryRepository {
  List<ConversionHistoryEntry> stored = const <ConversionHistoryEntry>[];

  @override
  Future<List<ConversionHistoryEntry>> loadHistory() async => stored;

  @override
  Future<void> saveHistory(List<ConversionHistoryEntry> entries) async {
    stored = List<ConversionHistoryEntry>.of(entries);
  }
}

final class _ThrowingHistoryRepository implements ConversionHistoryRepository {
  @override
  Future<List<ConversionHistoryEntry>> loadHistory() async {
    throw StateError('Simulated storage read error');
  }

  @override
  Future<void> saveHistory(List<ConversionHistoryEntry> entries) async {
    throw StateError('Simulated storage write error');
  }
}

void main() {
  group('ConverterViewModel', () {
    late _InMemoryHistoryRepository historyRepository;
    late ConverterViewModel viewModel;
    late DateTime fakeNow;

    setUp(() {
      historyRepository = _InMemoryHistoryRepository();
      fakeNow = DateTime(2026, 12, 8, 16, 0);
      viewModel = ConverterViewModel(
        registry: ConverterRegistry.standard(),
        historyRepository: historyRepository,
        clock: () => fakeNow,
      );
    });

    test('computes live conversion and supports swapping units', () {
      viewModel.updateInput('33');
      expect(viewModel.formattedOutput, '91.4 °F');
      expect(viewModel.errorMessage, isNull);

      viewModel.swapUnits();
      expect(viewModel.fromUnit, TemperatureUnits.fahrenheit);
      expect(viewModel.toUnit, TemperatureUnits.celsius);
      expect(viewModel.formattedOutput, '0.5556 °C');
    });

    test('auto-swaps opposite unit when selecting identical from/to unit', () {
      viewModel.selectFromUnit(TemperatureUnits.fahrenheit);
      expect(viewModel.fromUnit, TemperatureUnits.fahrenheit);
      expect(viewModel.toUnit, TemperatureUnits.celsius);

      viewModel.selectToUnit(TemperatureUnits.fahrenheit);
      expect(viewModel.fromUnit, TemperatureUnits.celsius);
      expect(viewModel.toUnit, TemperatureUnits.fahrenheit);
    });

    test('switches categories, applies presets, and clears input cleanly', () {
      viewModel.selectCategory(UnitCategory.mass);
      expect(viewModel.fromUnit, MassUnits.kilogram);
      expect(viewModel.toUnit, MassUnits.gram);

      viewModel.applyPreset(MassUnits.presets.first);
      expect(viewModel.rawInput, '500');
      expect(viewModel.fromUnit, MassUnits.gram);
      expect(viewModel.formattedOutput, '0.5 kg');

      viewModel.clearInput();
      expect(viewModel.rawInput, '');
      expect(viewModel.outcome, isNull);
    });

    test(
      'saves, deduplicates, limits to 10 items, removes, and restores history',
      () async {
        for (int i = 1; i <= 12; i++) {
          fakeNow = DateTime(2026, 12, 8, 16, i);
          viewModel.updateInput('$i');
          expect(await viewModel.saveCurrentToHistory(), isTrue);
        }

        expect(viewModel.history.length, ConverterViewModel.maxHistoryEntries);
        expect(viewModel.history.first.inputValue, 12);
        expect(identical(viewModel.history, viewModel.history), isTrue);
        expect(() => viewModel.history.clear(), throwsUnsupportedError);

        // Re-saving an existing conversion moves it to the top without duplicating.
        viewModel.updateInput('10');
        await viewModel.saveCurrentToHistory();
        expect(viewModel.history.length, ConverterViewModel.maxHistoryEntries);
        expect(viewModel.history.first.inputValue, 10);

        // Restoring an entry switches category, units, and value.
        viewModel.selectCategory(UnitCategory.length);
        viewModel.updateInput('5');
        expect(viewModel.fromUnit, LengthUnits.meter);

        viewModel.restoreHistoryEntry(viewModel.history.first);
        expect(viewModel.selectedCategory, UnitCategory.temperature);
        expect(viewModel.rawInput, '10');
        expect(viewModel.formattedOutput, '50 °F');

        await viewModel.removeHistoryAt(0);
        expect(
          viewModel.history.length,
          ConverterViewModel.maxHistoryEntries - 1,
        );

        await viewModel.clearHistory();
        expect(viewModel.history, isEmpty);
        expect(historyRepository.stored, isEmpty);
      },
    );

    test('does not save invalid input to history', () async {
      viewModel.updateInput('abc');
      expect(viewModel.errorMessage, isNotNull);
      expect(await viewModel.saveCurrentToHistory(), isFalse);
      expect(viewModel.history, isEmpty);
    });

    test(
      'reports overflow errors and blocks saving overflow to history',
      () async {
        viewModel.updateInput('1e308');
        expect(viewModel.errorMessage, isNotNull);
        expect(viewModel.formattedOutput, isNull);
        expect(viewModel.hasValidResult, isFalse);
        expect(await viewModel.saveCurrentToHistory(), isFalse);
        expect(viewModel.history, isEmpty);

        viewModel.selectCategory(UnitCategory.mass);
        viewModel.selectFromUnit(MassUnits.ton);
        viewModel.selectToUnit(MassUnits.kilogram);
        viewModel.updateInput('1e305');
        expect(viewModel.errorMessage, isNotNull);
        expect(viewModel.formattedOutput, isNull);
        expect(await viewModel.saveCurrentToHistory(), isFalse);

        viewModel.selectCategory(UnitCategory.length);
        viewModel.selectFromUnit(LengthUnits.kilometer);
        viewModel.selectToUnit(LengthUnits.centimeter);
        viewModel.updateInput('1e305');
        expect(viewModel.errorMessage, isNotNull);
        expect(viewModel.formattedOutput, isNull);
        expect(await viewModel.saveCurrentToHistory(), isFalse);
      },
    );

    test('formats small unit conversions without rounding to zero', () {
      viewModel.selectCategory(UnitCategory.mass);
      viewModel.selectFromUnit(MassUnits.gram);
      viewModel.selectToUnit(MassUnits.ton);

      viewModel.updateInput('1');
      expect(viewModel.formattedOutput, '0.000001 tấn');

      viewModel.updateInput('49');
      expect(viewModel.formattedOutput, '0.000049 tấn');

      viewModel.selectCategory(UnitCategory.length);
      viewModel.selectFromUnit(LengthUnits.centimeter);
      viewModel.selectToUnit(LengthUnits.kilometer);

      viewModel.updateInput('1');
      expect(viewModel.formattedOutput, '0.00001 km');
    });

    test(
      'preserves exact precision when saving and restoring history',
      () async {
        viewModel.selectCategory(UnitCategory.mass);
        viewModel.selectFromUnit(MassUnits.kilogram);
        viewModel.selectToUnit(MassUnits.gram);

        viewModel.updateInput('1.23456');
        expect(viewModel.formattedOutput, '1234.56 g');
        expect(await viewModel.saveCurrentToHistory(), isTrue);

        viewModel.updateInput('0.00001');
        expect(viewModel.formattedOutput, '0.01 g');
        expect(await viewModel.saveCurrentToHistory(), isTrue);

        final ConversionHistoryEntry smallEntry = viewModel.history[0];
        final ConversionHistoryEntry preciseEntry = viewModel.history[1];

        viewModel.selectCategory(UnitCategory.temperature);
        viewModel.updateInput('25');

        viewModel.restoreHistoryEntry(preciseEntry);
        expect(viewModel.selectedCategory, UnitCategory.mass);
        expect(viewModel.rawInput, '1.23456');
        expect(viewModel.formattedOutput, '1234.56 g');

        viewModel.restoreHistoryEntry(smallEntry);
        expect(viewModel.rawInput, '0.00001');
        expect(viewModel.formattedOutput, '0.01 g');

        // Legacy history entries without rawInput also restore with full precision.
        final ConversionHistoryEntry legacyEntry = ConversionHistoryEntry(
          category: UnitCategory.mass,
          inputValue: 1.23456,
          fromUnit: MassUnits.kilogram,
          outputValue: 1234.56,
          toUnit: MassUnits.gram,
          timestamp: fakeNow,
        );
        viewModel.restoreHistoryEntry(legacyEntry);
        expect(viewModel.rawInput, '1.23456');
        expect(viewModel.formattedOutput, '1234.56 g');
      },
    );

    test('handles -0, -5e-10 K, leading "-", and category switches cleanly', () async {
      // Typing "-" in temperature is an incomplete signed input (no red error).
      viewModel.updateInput('-');
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.formattedOutput, isNull);
      expect(viewModel.hasValidResult, isFalse);
      expect(await viewModel.saveCurrentToHistory(), isFalse);

      // Strict Kelvin lower bound rejects -5e-10 K.
      viewModel.selectFromUnit(TemperatureUnits.kelvin);
      viewModel.updateInput('-5e-10');
      expect(viewModel.errorMessage, isNotNull);
      expect(viewModel.hasValidResult, isFalse);

      // Switching from Temperature with negative input to Mass/Length resets input cleanly.
      viewModel.selectFromUnit(TemperatureUnits.celsius);
      viewModel.updateInput('-10');
      expect(viewModel.formattedOutput, '14 °F');

      viewModel.selectCategory(UnitCategory.mass);
      expect(viewModel.rawInput, '');
      expect(viewModel.outcome, isNull);
      expect(viewModel.errorMessage, isNull);

      // -0 is rejected in Mass and Length.
      viewModel.updateInput('-0');
      expect(viewModel.errorMessage, isNotNull);
      expect(viewModel.hasValidResult, isFalse);

      viewModel.selectCategory(UnitCategory.length);
      viewModel.updateInput('-0');
      expect(viewModel.errorMessage, isNotNull);
      expect(viewModel.hasValidResult, isFalse);

      // Switching from Temperature with negative input to Length also clears input cleanly.
      viewModel.selectCategory(UnitCategory.temperature);
      viewModel.updateInput('-25');
      viewModel.selectCategory(UnitCategory.length);
      expect(viewModel.rawInput, '');
      expect(viewModel.outcome, isNull);
      expect(viewModel.errorMessage, isNull);
    });

    test(
      'treats incomplete decimal prefixes neutrally without flashing errors',
      () async {
        // Temperature allows leading ".", ",", "-.", and "-," while typing.
        for (final String partial in <String>['.', ',', '-.', '-,']) {
          viewModel.updateInput(partial);
          expect(viewModel.errorMessage, isNull);
          expect(viewModel.formattedOutput, isNull);
          expect(viewModel.hasValidResult, isFalse);
          expect(await viewModel.saveCurrentToHistory(), isFalse);
        }

        // Completing the decimal immediately produces a valid conversion.
        viewModel.updateInput('-.5');
        expect(viewModel.errorMessage, isNull);
        expect(viewModel.formattedOutput, '31.1 °F');

        // Unsigned categories allow "." and "," neutrally, but still reject "-.".
        viewModel.selectCategory(UnitCategory.mass);
        viewModel.updateInput('.');
        expect(viewModel.errorMessage, isNull);
        expect(viewModel.formattedOutput, isNull);

        viewModel.updateInput('.5');
        expect(viewModel.errorMessage, isNull);
        expect(viewModel.formattedOutput, '500 g');

        viewModel.updateInput('-.');
        expect(viewModel.errorMessage, isNotNull);
        expect(viewModel.hasValidResult, isFalse);
      },
    );

    test(
      'swallows storage errors safely during initialize and mutations',
      () async {
        final ConverterViewModel resilientVm = ConverterViewModel(
          registry: ConverterRegistry.standard(),
          historyRepository: _ThrowingHistoryRepository(),
          clock: () => fakeNow,
        );

        await expectLater(resilientVm.initialize(), completes);
        expect(resilientVm.history, isEmpty);

        resilientVm.updateInput('100');
        expect(await resilientVm.saveCurrentToHistory(), isTrue);
        expect(resilientVm.history.length, 1);

        await expectLater(resilientVm.removeHistoryAt(0), completes);
        expect(resilientVm.history, isEmpty);

        resilientVm.updateInput('50');
        await resilientVm.saveCurrentToHistory();
        await expectLater(resilientVm.clearHistory(), completes);
        expect(resilientVm.history, isEmpty);
      },
    );

    test(
      'persists and restores last converter selection across launches',
      () async {
        final InMemoryPreferencesRepository repo =
            InMemoryPreferencesRepository();
        final ConverterViewModel firstSession = ConverterViewModel(
          registry: ConverterRegistry.standard(),
          historyRepository: repo,
          selectionRepository: repo,
          clock: () => fakeNow,
        );

        firstSession.selectCategory(UnitCategory.volume);
        firstSession.selectFromUnit(VolumeUnits.cubicMeter);
        firstSession.selectToUnit(VolumeUnits.gallon);
        await Future<void>.delayed(Duration.zero);

        final ConverterViewModel secondSession = ConverterViewModel(
          registry: ConverterRegistry.standard(),
          historyRepository: repo,
          selectionRepository: repo,
          clock: () => fakeNow,
        );
        await secondSession.initialize();

        expect(secondSession.selectedCategory, UnitCategory.volume);
        expect(secondSession.fromUnit, VolumeUnits.cubicMeter);
        expect(secondSession.toUnit, VolumeUnits.gallon);
      },
    );

    test('computes live alternative conversions for remaining units in active category', () {
      viewModel.selectCategory(UnitCategory.area);
      viewModel.updateInput('1');

      // Default is m² -> cm²; alternatives should include ha and km².
      expect(viewModel.alternativeConversions.length, 2);
      expect(
        viewModel.alternativeConversions.map(
          (ConversionSuccess item) => item.toUnit,
        ),
        <Object>[AreaUnits.hectare, AreaUnits.squareKilometer],
      );

      viewModel.updateInput('invalid');
      expect(viewModel.alternativeConversions, isEmpty);

      viewModel.clearInput();
      expect(viewModel.alternativeConversions, isEmpty);
    });

    test('pins history items, protects them from unpinned eviction/clear, and supports undo restore', () async {
      viewModel.updateInput('0');
      await viewModel.saveCurrentToHistory();
      viewModel.updateInput('100');
      await viewModel.saveCurrentToHistory();

      // Pin the older entry ("0 °C") which is currently at index 1.
      await viewModel.toggleHistoryPin(1);
      expect(viewModel.history.first.inputValue, 0);
      expect(viewModel.history.first.isPinned, isTrue);
      expect(viewModel.history[1].inputValue, 100);
      expect(viewModel.history[1].isPinned, isFalse);

      // Save 10 more entries: the pinned entry remains protected at the top.
      for (int i = 1; i <= 10; i++) {
        viewModel.updateInput('$i');
        await viewModel.saveCurrentToHistory();
      }
      expect(viewModel.history.length, ConverterViewModel.maxHistoryEntries);
      expect(viewModel.history.first.inputValue, 0);
      expect(viewModel.history.first.isPinned, isTrue);

      // Clear unpinned keeps pinned items and returns previous snapshot for undo.
      final List<ConversionHistoryEntry> beforeClear = await viewModel
          .clearHistory();
      expect(beforeClear.length, ConverterViewModel.maxHistoryEntries);
      expect(viewModel.history.length, 1);
      expect(viewModel.history.single.isPinned, isTrue);

      await viewModel.restoreHistorySnapshot(beforeClear);
      expect(viewModel.history.length, ConverterViewModel.maxHistoryEntries);

      // Removing an item returns it; clearHistory(includePinned: true) empties all.
      final ConversionHistoryEntry? removed = await viewModel.removeHistoryAt(
        1,
      );
      expect(removed, isNotNull);
      expect(
        viewModel.history.length,
        ConverterViewModel.maxHistoryEntries - 1,
      );

      await viewModel.clearHistory(includePinned: true);
      expect(viewModel.history, isEmpty);
    });
  });
}

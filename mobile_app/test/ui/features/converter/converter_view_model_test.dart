import 'package:flutter_test/flutter_test.dart';
import 'package:stocktaking_app/data/repositories/preferences_repository.dart';
import 'package:stocktaking_app/domain/converters/converter_registry.dart';
import 'package:stocktaking_app/domain/converters/length_units.dart';
import 'package:stocktaking_app/domain/converters/mass_units.dart';
import 'package:stocktaking_app/domain/converters/temperature_converter.dart';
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
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:stocktaking_app/domain/converters/converter_registry.dart';
import 'package:stocktaking_app/domain/converters/length_units.dart';
import 'package:stocktaking_app/domain/converters/mass_units.dart';
import 'package:stocktaking_app/domain/converters/temperature_converter.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';
import 'package:stocktaking_app/l10n/generated/app_localizations_en.dart';
import 'package:stocktaking_app/l10n/generated/app_localizations_vi.dart';
import 'package:stocktaking_app/ui/core/l10n/converter_localizer.dart';

void main() {
  final ConverterLocalizer en = ConverterLocalizer(AppLocalizationsEn());
  final ConverterLocalizer vi = ConverterLocalizer(AppLocalizationsVi());

  group('ConverterLocalizer', () {
    test(
      'localizes categories, unit names, symbols, and presets in EN and VI',
      () {
        expect(en.categoryLabel(UnitCategory.temperature), 'Temperature');
        expect(en.categoryLabel(UnitCategory.mass), 'Mass');
        expect(en.categoryLabel(UnitCategory.length), 'Length');

        expect(vi.categoryLabel(UnitCategory.temperature), 'Nhiệt độ');
        expect(vi.categoryLabel(UnitCategory.mass), 'Khối lượng');
        expect(vi.categoryLabel(UnitCategory.length), 'Độ dài');

        expect(en.unitDisplayLabel(TemperatureUnits.celsius), 'Celsius (°C)');
        expect(en.unitDisplayLabel(MassUnits.ton), 'Metric ton (t)');
        expect(en.unitDisplayLabel(LengthUnits.meter), 'Meter (m)');
        expect(en.unitDisplayLabel(LengthUnits.centimeter), 'Centimeter (cm)');

        expect(vi.unitDisplayLabel(TemperatureUnits.celsius), 'Độ C (°C)');
        expect(vi.unitDisplayLabel(MassUnits.ton), 'Tấn (tấn)');
        expect(vi.unitDisplayLabel(LengthUnits.meter), 'Mét (m)');

        expect(
          en.presetChipLabel(const TemperatureConverter().presets.first),
          'Freezing (0 °C)',
        );
        expect(
          vi.presetChipLabel(const TemperatureConverter().presets.first),
          'Đóng băng (0 °C)',
        );
        expect(en.presetChipLabel(MassUnits.presets.last), '1 t');
        expect(vi.presetChipLabel(MassUnits.presets.last), '1 tấn');
      },
    );

    test('localizes outputs, formulas, and history summaries', () {
      const ConversionSuccess tonSuccess = ConversionSuccess(
        inputValue: 1,
        fromUnit: MassUnits.gram,
        outputValue: 1e-6,
        toUnit: MassUnits.ton,
        formula: '1 tấn = 1000000 g',
      );

      expect(en.formatOutput(tonSuccess), '0.000001 t');
      expect(vi.formatOutput(tonSuccess), '0.000001 tấn');

      expect(
        en.formatFormula(
          rawFormula: '1 tấn = 1000000 g',
          fromUnit: MassUnits.gram,
          toUnit: MassUnits.ton,
        ),
        '1 t = 1000000 g',
      );
      expect(
        vi.formatFormula(
          rawFormula: '1 tấn = 1000000 g',
          fromUnit: MassUnits.gram,
          toUnit: MassUnits.ton,
        ),
        '1 tấn = 1000000 g',
      );

      final ConversionHistoryEntry entry = ConversionHistoryEntry(
        category: UnitCategory.mass,
        inputValue: 1,
        fromUnit: MassUnits.gram,
        outputValue: 1e-6,
        toUnit: MassUnits.ton,
        timestamp: DateTime(2026, 12, 8, 16, 15),
      );
      expect(en.formatHistorySummary(entry), '1 g = 0.000001 t');
      expect(vi.formatHistorySummary(entry), '1 g = 0.000001 tấn');
      expect(en.formatExpression(tonSuccess), '1 g = 0.000001 t');
      expect(vi.formatExpression(tonSuccess), '1 g = 0.000001 tấn');
    });

    test(
      'covers EN and VI translations for every registered category and unit',
      () {
        final ConverterRegistry registry = ConverterRegistry.standard();
        for (final UnitCategory category in registry.categories) {
          expect(en.categoryLabel(category), isNotEmpty);
          expect(vi.categoryLabel(category), isNotEmpty);

          for (final MeasurementUnit unit
              in registry.converterFor(category).units) {
            expect(en.unitName(unit), isNotEmpty);
            expect(vi.unitName(unit), isNotEmpty);
            expect(en.unitSymbol(unit), isNotEmpty);
            expect(vi.unitSymbol(unit), isNotEmpty);
          }
        }
        expect(en.categoryLabel(UnitCategory.area), 'Area');
        expect(vi.categoryLabel(UnitCategory.area), 'Diện tích');
        expect(en.categoryLabel(UnitCategory.volume), 'Volume');
        expect(vi.categoryLabel(UnitCategory.volume), 'Thể tích');
      },
    );

    test('localizes all ConversionErrorType variants in EN and VI', () {
      expect(
        en.errorMessage(
          const ConversionFailure(
            errorType: ConversionErrorType.invalidNumber,
            message: '',
          ),
          category: UnitCategory.mass,
          fromUnit: MassUnits.kilogram,
        ),
        'Please enter a valid number',
      );
      expect(
        en.errorMessage(
          const ConversionFailure(
            errorType: ConversionErrorType.overflow,
            message: '',
          ),
          category: UnitCategory.mass,
          fromUnit: MassUnits.ton,
        ),
        'Value is too large and exceeds calculation limits',
      );
      expect(
        en.errorMessage(
          const ConversionFailure(
            errorType: ConversionErrorType.negativeNotAllowed,
            message: '',
          ),
          category: UnitCategory.mass,
          fromUnit: MassUnits.kilogram,
        ),
        'Mass cannot be negative',
      );
      expect(
        en.errorMessage(
          const ConversionFailure(
            errorType: ConversionErrorType.unsupportedUnit,
            message: '',
          ),
          category: UnitCategory.length,
          fromUnit: LengthUnits.meter,
        ),
        'Unsupported length unit',
      );
      expect(
        en.errorMessage(
          const ConversionFailure(
            errorType: ConversionErrorType.belowAbsoluteZero,
            message: '',
          ),
          category: UnitCategory.temperature,
          fromUnit: TemperatureUnits.celsius,
        ),
        'Temperature cannot be below -273.15 °C (absolute zero)',
      );
      expect(
        en.errorMessage(
          const ConversionFailure(
            errorType: ConversionErrorType.belowAbsoluteZero,
            message: '',
          ),
          category: UnitCategory.temperature,
          fromUnit: TemperatureUnits.fahrenheit,
        ),
        'Temperature cannot be below -459.67 °F (absolute zero)',
      );
      expect(
        en.errorMessage(
          const ConversionFailure(
            errorType: ConversionErrorType.belowAbsoluteZero,
            message: '',
          ),
          category: UnitCategory.temperature,
          fromUnit: TemperatureUnits.kelvin,
        ),
        'Kelvin temperature cannot be below 0 K',
      );
      expect(
        vi.errorMessage(
          const ConversionFailure(
            errorType: ConversionErrorType.negativeNotAllowed,
            message: '',
          ),
          category: UnitCategory.length,
          fromUnit: LengthUnits.meter,
        ),
        'Độ dài không thể là số âm',
      );
    });
  });
}

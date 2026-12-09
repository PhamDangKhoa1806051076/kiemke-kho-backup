import 'package:flutter_test/flutter_test.dart';
import 'package:stocktaking_app/domain/converters/length_units.dart';
import 'package:stocktaking_app/domain/converters/linear_unit_converter.dart';
import 'package:stocktaking_app/domain/converters/mass_units.dart';
import 'package:stocktaking_app/domain/converters/temperature_converter.dart';
import 'package:stocktaking_app/domain/converters/unit_converter.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';

void main() {
  group('Mass converter', () {
    late UnitConverter massConverter;

    setUp(() {
      massConverter = MassUnits.createConverter();
    });

    test('converts between g, kg, ton, and lb accurately', () {
      final ConversionOutcome kgToG = massConverter.convert(
        value: 2.5,
        from: MassUnits.kilogram,
        to: MassUnits.gram,
      );
      expect((kgToG as ConversionSuccess).outputValue, closeTo(2500.0, 1e-9));
      expect(kgToG.formula, '1 kg = 1000 g');

      final ConversionOutcome gToTon = massConverter.convert(
        value: 500000,
        from: MassUnits.gram,
        to: MassUnits.ton,
      );
      expect((gToTon as ConversionSuccess).outputValue, closeTo(0.5, 1e-9));
      expect(gToTon.formula, '1 tấn = 1000000 g');

      final ConversionOutcome lbToKg = massConverter.convert(
        value: 1,
        from: MassUnits.pound,
        to: MassUnits.kilogram,
      );
      expect(
        (lbToKg as ConversionSuccess).outputValue,
        closeTo(0.45359237, 1e-8),
      );
    });

    test('rejects negative mass values', () {
      final ConversionOutcome outcome = massConverter.convert(
        value: -1,
        from: MassUnits.kilogram,
        to: MassUnits.gram,
      );
      expect(outcome, isA<ConversionFailure>());
      expect(
        (outcome as ConversionFailure).errorType,
        ConversionErrorType.negativeNotAllowed,
      );
    });
  });

  group('Length converter', () {
    late UnitConverter lengthConverter;

    setUp(() {
      lengthConverter = LengthUnits.createConverter();
    });

    test('converts between cm, m, km, and inch accurately', () {
      final ConversionOutcome inchToCm = lengthConverter.convert(
        value: 1,
        from: LengthUnits.inch,
        to: LengthUnits.centimeter,
      );
      expect((inchToCm as ConversionSuccess).outputValue, closeTo(2.54, 1e-9));
      expect(inchToCm.formula, '1 in = 2.54 cm');

      final ConversionOutcome kmToM = lengthConverter.convert(
        value: 1.5,
        from: LengthUnits.kilometer,
        to: LengthUnits.meter,
      );
      expect((kmToM as ConversionSuccess).outputValue, closeTo(1500.0, 1e-9));
    });

    test('rejects negative length and cross-category units', () {
      final ConversionOutcome negative = lengthConverter.convert(
        value: -0.5,
        from: LengthUnits.meter,
        to: LengthUnits.centimeter,
      );
      expect(
        (negative as ConversionFailure).errorType,
        ConversionErrorType.negativeNotAllowed,
      );

      final ConversionOutcome crossCategory = lengthConverter.convert(
        value: 10,
        from: LengthUnits.meter,
        to: TemperatureUnits.celsius,
      );
      expect(
        (crossCategory as ConversionFailure).errorType,
        ConversionErrorType.unsupportedUnit,
      );
    });
  });

  group('LinearUnitConverter invariants', () {
    test('throws ArgumentError on invalid construction parameters', () {
      expect(
        () => LinearUnitConverter(
          category: UnitCategory.length,
          units: const <MeasurementUnit>[],
          toBaseFactors: const <String, double>{},
          presets: const <QuickPreset>[],
          defaultFromUnit: LengthUnits.meter,
          defaultToUnit: LengthUnits.centimeter,
        ),
        throwsArgumentError,
      );

      expect(
        () => LinearUnitConverter(
          category: UnitCategory.length,
          units: const <MeasurementUnit>[LengthUnits.meter],
          toBaseFactors: const <String, double>{'meter': 0},
          presets: const <QuickPreset>[],
          defaultFromUnit: LengthUnits.meter,
          defaultToUnit: LengthUnits.meter,
        ),
        throwsArgumentError,
      );

      expect(
        () => LinearUnitConverter(
          category: UnitCategory.length,
          units: const <MeasurementUnit>[MassUnits.kilogram],
          toBaseFactors: const <String, double>{'kilogram': 1.0},
          presets: const <QuickPreset>[],
          defaultFromUnit: MassUnits.kilogram,
          defaultToUnit: MassUnits.kilogram,
        ),
        throwsArgumentError,
      );
    });

    test('exposes unmodifiable unit and preset collections', () {
      final UnitConverter converter = MassUnits.createConverter();
      expect(() => converter.units.add(MassUnits.gram), throwsUnsupportedError);
      expect(() => converter.presets.clear(), throwsUnsupportedError);
    });
  });
}

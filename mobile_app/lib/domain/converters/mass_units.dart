import 'package:stocktaking_app/domain/converters/linear_unit_converter.dart';
import 'package:stocktaking_app/domain/converters/unit_converter.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';

final class MassUnits {
  const MassUnits._();

  static const double _gramsPerMilligram = 0.001;
  static const double _gramsPerKilogram = 1000.0;
  static const double _gramsPerTon = 1000000.0;
  static const double _gramsPerPound = 453.59237;
  static const double _gramsPerOunce = 28.349523125;

  static const MeasurementUnit milligram = MeasurementUnit(
    id: 'milligram',
    name: 'Miligram',
    symbol: 'mg',
    category: UnitCategory.mass,
  );

  static const MeasurementUnit gram = MeasurementUnit(
    id: 'gram',
    name: 'Gram',
    symbol: 'g',
    category: UnitCategory.mass,
  );

  static const MeasurementUnit kilogram = MeasurementUnit(
    id: 'kilogram',
    name: 'Kilogram',
    symbol: 'kg',
    category: UnitCategory.mass,
  );

  static const MeasurementUnit ton = MeasurementUnit(
    id: 'ton',
    name: 'Tấn',
    symbol: 'tấn',
    category: UnitCategory.mass,
  );

  static const MeasurementUnit pound = MeasurementUnit(
    id: 'pound',
    name: 'Pound',
    symbol: 'lb',
    category: UnitCategory.mass,
  );

  static const MeasurementUnit ounce = MeasurementUnit(
    id: 'ounce',
    name: 'Ounce',
    symbol: 'oz',
    category: UnitCategory.mass,
  );

  static const List<MeasurementUnit> all = <MeasurementUnit>[
    milligram,
    gram,
    kilogram,
    ton,
    pound,
    ounce,
  ];

  static const Map<String, double> toGramFactors = <String, double>{
    'milligram': _gramsPerMilligram,
    'gram': 1.0,
    'kilogram': _gramsPerKilogram,
    'ton': _gramsPerTon,
    'pound': _gramsPerPound,
    'ounce': _gramsPerOunce,
  };

  static const List<QuickPreset> presets = <QuickPreset>[
    QuickPreset(label: '500 g', value: 500, unit: gram),
    QuickPreset(label: '1 kg', value: 1, unit: kilogram),
    QuickPreset(label: '10 kg', value: 10, unit: kilogram),
    QuickPreset(label: '1 tấn', value: 1, unit: ton),
  ];

  static UnitConverter createConverter() {
    return LinearUnitConverter(
      category: UnitCategory.mass,
      units: all,
      toBaseFactors: toGramFactors,
      presets: presets,
      defaultFromUnit: kilogram,
      defaultToUnit: gram,
    );
  }
}

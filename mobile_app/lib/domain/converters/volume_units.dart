import 'package:stocktaking_app/domain/converters/linear_unit_converter.dart';
import 'package:stocktaking_app/domain/converters/unit_converter.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';

final class VolumeUnits {
  const VolumeUnits._();

  static const double _litersPerMilliliter = 0.001;
  static const double _litersPerCubicMeter = 1000.0;
  static const double _litersPerGallon = 3.785411784;

  static const MeasurementUnit milliliter = MeasurementUnit(
    id: 'milliliter',
    name: 'Mililit',
    symbol: 'mL',
    category: UnitCategory.volume,
  );

  static const MeasurementUnit liter = MeasurementUnit(
    id: 'liter',
    name: 'Lít',
    symbol: 'L',
    category: UnitCategory.volume,
  );

  static const MeasurementUnit cubicMeter = MeasurementUnit(
    id: 'cubicMeter',
    name: 'Mét khối',
    symbol: 'm³',
    category: UnitCategory.volume,
  );

  static const MeasurementUnit gallon = MeasurementUnit(
    id: 'gallon',
    name: 'Gallon',
    symbol: 'gal',
    category: UnitCategory.volume,
  );

  static const List<MeasurementUnit> all = <MeasurementUnit>[
    milliliter,
    liter,
    cubicMeter,
    gallon,
  ];

  static const Map<String, double> toLiterFactors = <String, double>{
    'milliliter': _litersPerMilliliter,
    'liter': 1.0,
    'cubicMeter': _litersPerCubicMeter,
    'gallon': _litersPerGallon,
  };

  static const List<QuickPreset> presets = <QuickPreset>[
    QuickPreset(label: '250 mL', value: 250, unit: milliliter),
    QuickPreset(label: '1 L', value: 1, unit: liter),
    QuickPreset(label: '10 L', value: 10, unit: liter),
    QuickPreset(label: '1 m³', value: 1, unit: cubicMeter),
  ];

  static UnitConverter createConverter() {
    return LinearUnitConverter(
      category: UnitCategory.volume,
      units: all,
      toBaseFactors: toLiterFactors,
      presets: presets,
      defaultFromUnit: liter,
      defaultToUnit: milliliter,
    );
  }
}

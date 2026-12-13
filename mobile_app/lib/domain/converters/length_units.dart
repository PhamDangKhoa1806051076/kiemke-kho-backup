import 'package:stocktaking_app/domain/converters/linear_unit_converter.dart';
import 'package:stocktaking_app/domain/converters/unit_converter.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';

final class LengthUnits {
  const LengthUnits._();

  static const double _metersPerMillimeter = 0.001;
  static const double _metersPerCentimeter = 0.01;
  static const double _metersPerKilometer = 1000.0;
  static const double _metersPerInch = 0.0254;
  static const double _metersPerFoot = 0.3048;

  static const MeasurementUnit millimeter = MeasurementUnit(
    id: 'millimeter',
    name: 'Milimet',
    symbol: 'mm',
    category: UnitCategory.length,
  );

  static const MeasurementUnit centimeter = MeasurementUnit(
    id: 'centimeter',
    name: 'Centimet',
    symbol: 'cm',
    category: UnitCategory.length,
  );

  static const MeasurementUnit meter = MeasurementUnit(
    id: 'meter',
    name: 'Mét',
    symbol: 'm',
    category: UnitCategory.length,
  );

  static const MeasurementUnit kilometer = MeasurementUnit(
    id: 'kilometer',
    name: 'Kilomet',
    symbol: 'km',
    category: UnitCategory.length,
  );

  static const MeasurementUnit inch = MeasurementUnit(
    id: 'inch',
    name: 'Inch',
    symbol: 'in',
    category: UnitCategory.length,
  );

  static const MeasurementUnit foot = MeasurementUnit(
    id: 'foot',
    name: 'Foot',
    symbol: 'ft',
    category: UnitCategory.length,
  );

  static const List<MeasurementUnit> all = <MeasurementUnit>[
    millimeter,
    centimeter,
    meter,
    kilometer,
    inch,
    foot,
  ];

  static const Map<String, double> toMeterFactors = <String, double>{
    'millimeter': _metersPerMillimeter,
    'centimeter': _metersPerCentimeter,
    'meter': 1.0,
    'kilometer': _metersPerKilometer,
    'inch': _metersPerInch,
    'foot': _metersPerFoot,
  };

  static const List<QuickPreset> presets = <QuickPreset>[
    QuickPreset(label: '100 cm', value: 100, unit: centimeter),
    QuickPreset(label: '1 m', value: 1, unit: meter),
    QuickPreset(label: '1 km', value: 1, unit: kilometer),
    QuickPreset(label: '10 in', value: 10, unit: inch),
  ];

  static UnitConverter createConverter() {
    return LinearUnitConverter(
      category: UnitCategory.length,
      units: all,
      toBaseFactors: toMeterFactors,
      presets: presets,
      defaultFromUnit: meter,
      defaultToUnit: centimeter,
    );
  }
}

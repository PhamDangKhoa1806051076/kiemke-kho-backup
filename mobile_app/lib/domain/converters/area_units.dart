import 'package:stocktaking_app/domain/converters/linear_unit_converter.dart';
import 'package:stocktaking_app/domain/converters/unit_converter.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';

final class AreaUnits {
  const AreaUnits._();

  static const double _squareMetersPerSquareCentimeter = 0.0001;
  static const double _squareMetersPerHectare = 10000.0;
  static const double _squareMetersPerSquareKilometer = 1000000.0;

  static const MeasurementUnit squareCentimeter = MeasurementUnit(
    id: 'squareCentimeter',
    name: 'Centimet vuông',
    symbol: 'cm²',
    category: UnitCategory.area,
  );

  static const MeasurementUnit squareMeter = MeasurementUnit(
    id: 'squareMeter',
    name: 'Mét vuông',
    symbol: 'm²',
    category: UnitCategory.area,
  );

  static const MeasurementUnit hectare = MeasurementUnit(
    id: 'hectare',
    name: 'Hecta',
    symbol: 'ha',
    category: UnitCategory.area,
  );

  static const MeasurementUnit squareKilometer = MeasurementUnit(
    id: 'squareKilometer',
    name: 'Kilomet vuông',
    symbol: 'km²',
    category: UnitCategory.area,
  );

  static const List<MeasurementUnit> all = <MeasurementUnit>[
    squareCentimeter,
    squareMeter,
    hectare,
    squareKilometer,
  ];

  static const Map<String, double> toSquareMeterFactors = <String, double>{
    'squareCentimeter': _squareMetersPerSquareCentimeter,
    'squareMeter': 1.0,
    'hectare': _squareMetersPerHectare,
    'squareKilometer': _squareMetersPerSquareKilometer,
  };

  static const List<QuickPreset> presets = <QuickPreset>[
    QuickPreset(label: '100 cm²', value: 100, unit: squareCentimeter),
    QuickPreset(label: '1 m²', value: 1, unit: squareMeter),
    QuickPreset(label: '100 m²', value: 100, unit: squareMeter),
    QuickPreset(label: '1 ha', value: 1, unit: hectare),
  ];

  static UnitConverter createConverter() {
    return LinearUnitConverter(
      category: UnitCategory.area,
      units: all,
      toBaseFactors: toSquareMeterFactors,
      presets: presets,
      defaultFromUnit: squareMeter,
      defaultToUnit: squareCentimeter,
    );
  }
}

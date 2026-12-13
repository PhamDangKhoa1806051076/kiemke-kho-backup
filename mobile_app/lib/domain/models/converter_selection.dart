import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';

final class ConverterSelection {
  const ConverterSelection({
    required this.category,
    required this.fromUnit,
    required this.toUnit,
  });

  final UnitCategory category;
  final MeasurementUnit fromUnit;
  final MeasurementUnit toUnit;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ConverterSelection &&
            category == other.category &&
            fromUnit == other.fromUnit &&
            toUnit == other.toUnit;
  }

  @override
  int get hashCode => Object.hash(category, fromUnit, toUnit);
}

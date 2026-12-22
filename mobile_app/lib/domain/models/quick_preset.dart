import 'package:stocktaking_app/domain/models/measurement_unit.dart';

final class QuickPreset {
  const QuickPreset({
    this.id,
    required this.label,
    required this.value,
    required this.unit,
  });

  final String? id;
  final String label;
  final double value;
  final MeasurementUnit unit;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is QuickPreset &&
            id == other.id &&
            label == other.label &&
            value == other.value &&
            unit == other.unit;
  }

  @override
  int get hashCode => Object.hash(id, label, value, unit);

  @override
  String toString() => 'QuickPreset($label, $value ${unit.symbol})';
}

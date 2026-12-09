import 'package:stocktaking_app/domain/models/unit_category.dart';

final class MeasurementUnit {
  const MeasurementUnit({
    required this.id,
    required this.name,
    required this.symbol,
    required this.category,
  });

  final String id;
  final String name;
  final String symbol;
  final UnitCategory category;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MeasurementUnit &&
            id == other.id &&
            category == other.category;
  }

  @override
  int get hashCode => Object.hash(id, category);

  @override
  String toString() => '$name ($symbol)';
}

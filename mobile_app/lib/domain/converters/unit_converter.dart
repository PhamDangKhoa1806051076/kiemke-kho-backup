import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';

abstract interface class UnitConverter {
  UnitCategory get category;

  List<MeasurementUnit> get units;

  List<QuickPreset> get presets;

  MeasurementUnit get defaultFromUnit;

  MeasurementUnit get defaultToUnit;

  ConversionOutcome convert({
    required double value,
    required MeasurementUnit from,
    required MeasurementUnit to,
  });

  String describeFormula({
    required MeasurementUnit from,
    required MeasurementUnit to,
  });
}

import 'package:stocktaking_app/domain/converters/area_units.dart';
import 'package:stocktaking_app/domain/converters/length_units.dart';
import 'package:stocktaking_app/domain/converters/mass_units.dart';
import 'package:stocktaking_app/domain/converters/temperature_converter.dart';
import 'package:stocktaking_app/domain/converters/unit_converter.dart';
import 'package:stocktaking_app/domain/converters/volume_units.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';
import 'package:stocktaking_app/domain/services/number_formatter.dart';

final class ConverterRegistry {
  ConverterRegistry({required List<UnitConverter> converters})
    : this._(_buildMap(converters));

  ConverterRegistry._(Map<UnitCategory, UnitConverter> converters)
    : _converters = converters,
      categories = List<UnitCategory>.unmodifiable(converters.keys);

  factory ConverterRegistry.standard() {
    return ConverterRegistry(
      converters: <UnitConverter>[
        const TemperatureConverter(),
        MassUnits.createConverter(),
        LengthUnits.createConverter(),
        AreaUnits.createConverter(),
        VolumeUnits.createConverter(),
      ],
    );
  }

  final Map<UnitCategory, UnitConverter> _converters;

  final List<UnitCategory> categories;

  UnitConverter converterFor(UnitCategory category) {
    final UnitConverter? converter = _converters[category];
    if (converter == null) {
      throw ArgumentError.value(
        category,
        'category',
        'No converter registered for category ${category.name}',
      );
    }
    return converter;
  }

  ConversionOutcome convertText({
    required UnitCategory category,
    required String rawInput,
    required MeasurementUnit from,
    required MeasurementUnit to,
  }) {
    final double? parsedValue = NumberFormatter.parse(rawInput);
    if (parsedValue == null) {
      return const ConversionFailure(
        errorType: ConversionErrorType.invalidNumber,
        message: 'Vui lòng nhập một số hợp lệ',
      );
    }

    return converterFor(category)
        .convert(value: parsedValue, from: from, to: to);
  }

  List<ConversionSuccess> convertToOtherUnits({
    required UnitCategory category,
    required double value,
    required MeasurementUnit from,
    MeasurementUnit? excludeUnit,
  }) {
    final UnitConverter converter = converterFor(category);
    final List<ConversionSuccess> results = <ConversionSuccess>[];
    for (final MeasurementUnit unit in converter.units) {
      if (unit == from || unit == excludeUnit) {
        continue;
      }
      final ConversionOutcome outcome = converter.convert(
        value: value,
        from: from,
        to: unit,
      );
      if (outcome is ConversionSuccess) {
        results.add(outcome);
      }
    }
    return List<ConversionSuccess>.unmodifiable(results);
  }

  static Map<UnitCategory, UnitConverter> _buildMap(
    List<UnitConverter> converters,
  ) {
    final Map<UnitCategory, UnitConverter> map =
        <UnitCategory, UnitConverter>{};
    for (final UnitConverter converter in converters) {
      if (map.containsKey(converter.category)) {
        throw ArgumentError(
          'Duplicate converter registered for category ${converter.category.name}.',
        );
      }
      map[converter.category] = converter;
    }
    return Map<UnitCategory, UnitConverter>.unmodifiable(map);
  }
}

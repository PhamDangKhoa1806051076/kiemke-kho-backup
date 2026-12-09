import 'package:stocktaking_app/domain/converters/unit_converter.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';
import 'package:stocktaking_app/domain/services/number_formatter.dart';

final class LinearUnitConverter implements UnitConverter {
  LinearUnitConverter({
    required this.category,
    required List<MeasurementUnit> units,
    required Map<String, double> toBaseFactors,
    required List<QuickPreset> presets,
    required this.defaultFromUnit,
    required this.defaultToUnit,
    this.allowNegative = false,
  }) : _units = List<MeasurementUnit>.unmodifiable(units),
       _toBaseFactors = Map<String, double>.unmodifiable(toBaseFactors),
       _presets = List<QuickPreset>.unmodifiable(presets) {
    _validateInvariants();
  }

  @override
  final UnitCategory category;

  final List<MeasurementUnit> _units;
  final Map<String, double> _toBaseFactors;
  final List<QuickPreset> _presets;

  @override
  final MeasurementUnit defaultFromUnit;

  @override
  final MeasurementUnit defaultToUnit;

  final bool allowNegative;

  @override
  List<MeasurementUnit> get units => _units;

  @override
  List<QuickPreset> get presets => _presets;

  @override
  ConversionOutcome convert({
    required double value,
    required MeasurementUnit from,
    required MeasurementUnit to,
  }) {
    if (!value.isFinite) {
      return const ConversionFailure(
        errorType: ConversionErrorType.invalidNumber,
        message: 'Vui lòng nhập một số hợp lệ',
      );
    }

    final double? fromFactor = _factorFor(from);
    final double? toFactor = _factorFor(to);
    if (fromFactor == null || toFactor == null) {
      return ConversionFailure(
        errorType: ConversionErrorType.unsupportedUnit,
        message: 'Đơn vị ${category.label.toLowerCase()} không được hỗ trợ',
      );
    }

    if (!allowNegative && (value < 0 || value.isNegative)) {
      return ConversionFailure(
        errorType: ConversionErrorType.negativeNotAllowed,
        message: '${category.label} không thể là số âm',
      );
    }

    final double converted = from == to
        ? value
        : (value * fromFactor) / toFactor;
    if (!converted.isFinite) {
      return const ConversionFailure(
        errorType: ConversionErrorType.overflow,
        message: 'Giá trị quá lớn, vượt quá giới hạn tính toán',
      );
    }

    return ConversionSuccess(
      inputValue: value,
      fromUnit: from,
      outputValue: converted,
      toUnit: to,
      formula: describeFormula(from: from, to: to),
    );
  }

  @override
  String describeFormula({
    required MeasurementUnit from,
    required MeasurementUnit to,
  }) {
    if (from == to) {
      return '1 ${from.symbol} = 1 ${to.symbol}';
    }

    final double? fromFactor = _factorFor(from);
    final double? toFactor = _factorFor(to);
    if (fromFactor == null || toFactor == null) {
      return '${from.symbol} → ${to.symbol}';
    }

    final double ratio = fromFactor / toFactor;
    if (ratio >= 1) {
      final String formattedRatio = NumberFormatter.format(ratio);
      return '1 ${from.symbol} = $formattedRatio ${to.symbol}';
    }

    final String formattedInverse = NumberFormatter.format(
      toFactor / fromFactor,
    );
    return '1 ${to.symbol} = $formattedInverse ${from.symbol}';
  }

  double? _factorFor(MeasurementUnit unit) {
    if (unit.category != category) {
      return null;
    }
    return _toBaseFactors[unit.id];
  }

  void _validateInvariants() {
    if (_units.isEmpty) {
      throw ArgumentError('LinearUnitConverter requires at least one unit.');
    }

    for (final MeasurementUnit unit in _units) {
      if (unit.category != category) {
        throw ArgumentError(
          'Unit ${unit.id} does not match category ${category.name}.',
        );
      }
      final double? factor = _toBaseFactors[unit.id];
      if (factor == null || !factor.isFinite || factor <= 0) {
        throw ArgumentError(
          'Unit ${unit.id} must have a finite positive base factor.',
        );
      }
    }

    if (!_units.contains(defaultFromUnit) || !_units.contains(defaultToUnit)) {
      throw ArgumentError('Default units must be part of the unit list.');
    }
  }
}

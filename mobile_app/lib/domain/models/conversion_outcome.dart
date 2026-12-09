import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';

enum ConversionErrorType {
  invalidNumber,
  belowAbsoluteZero,
  negativeNotAllowed,
  unsupportedUnit,
  overflow,
}

sealed class ConversionOutcome {
  const ConversionOutcome();
}

final class ConversionSuccess extends ConversionOutcome {
  const ConversionSuccess({
    required this.inputValue,
    required this.fromUnit,
    required this.outputValue,
    required this.toUnit,
    required this.formula,
  });

  final double inputValue;
  final MeasurementUnit fromUnit;
  final double outputValue;
  final MeasurementUnit toUnit;
  final String formula;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ConversionSuccess &&
            inputValue == other.inputValue &&
            fromUnit == other.fromUnit &&
            outputValue == other.outputValue &&
            toUnit == other.toUnit &&
            formula == other.formula;
  }

  @override
  int get hashCode =>
      Object.hash(inputValue, fromUnit, outputValue, toUnit, formula);
}

final class ConversionFailure extends ConversionOutcome {
  const ConversionFailure({required this.errorType, required this.message});

  final ConversionErrorType errorType;
  final String message;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ConversionFailure &&
            errorType == other.errorType &&
            message == other.message;
  }

  @override
  int get hashCode => Object.hash(errorType, message);
}

final class ConversionHistoryEntry {
  const ConversionHistoryEntry({
    required this.category,
    required this.inputValue,
    required this.fromUnit,
    required this.outputValue,
    required this.toUnit,
    required this.timestamp,
    this.rawInput,
  });

  final UnitCategory category;
  final double inputValue;
  final MeasurementUnit fromUnit;
  final double outputValue;
  final MeasurementUnit toUnit;
  final DateTime timestamp;
  final String? rawInput;

  bool get hasFiniteValues => inputValue.isFinite && outputValue.isFinite;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ConversionHistoryEntry &&
            category == other.category &&
            inputValue == other.inputValue &&
            fromUnit == other.fromUnit &&
            outputValue == other.outputValue &&
            toUnit == other.toUnit &&
            timestamp == other.timestamp &&
            rawInput == other.rawInput;
  }

  @override
  int get hashCode => Object.hash(
    category,
    inputValue,
    fromUnit,
    outputValue,
    toUnit,
    timestamp,
    rawInput,
  );
}

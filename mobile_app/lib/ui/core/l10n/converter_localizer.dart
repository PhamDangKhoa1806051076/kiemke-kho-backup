import 'package:flutter/widgets.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';
import 'package:stocktaking_app/domain/services/number_formatter.dart';
import 'package:stocktaking_app/l10n/generated/app_localizations.dart';

/// Maps pure domain models and conversion outcomes to localized UI copy.
final class ConverterLocalizer {
  const ConverterLocalizer(this.l10n);

  factory ConverterLocalizer.of(BuildContext context) {
    return ConverterLocalizer(AppLocalizations.of(context));
  }

  final AppLocalizations l10n;

  String categoryLabel(UnitCategory category) {
    return switch (category) {
      UnitCategory.temperature => l10n.categoryTemperature,
      UnitCategory.mass => l10n.categoryMass,
      UnitCategory.length => l10n.categoryLength,
      UnitCategory.area => l10n.categoryArea,
      UnitCategory.volume => l10n.categoryVolume,
    };
  }

  String unitName(MeasurementUnit unit) {
    return switch (unit.id) {
      'celsius' => l10n.unitCelsiusName,
      'fahrenheit' => l10n.unitFahrenheitName,
      'kelvin' => l10n.unitKelvinName,
      'milligram' => l10n.unitMilligramName,
      'gram' => l10n.unitGramName,
      'kilogram' => l10n.unitKilogramName,
      'ton' => l10n.unitTonName,
      'pound' => l10n.unitPoundName,
      'ounce' => l10n.unitOunceName,
      'millimeter' => l10n.unitMillimeterName,
      'centimeter' => l10n.unitCentimeterName,
      'meter' => l10n.unitMeterName,
      'kilometer' => l10n.unitKilometerName,
      'inch' => l10n.unitInchName,
      'foot' => l10n.unitFootName,
      'squareCentimeter' => l10n.unitSquareCentimeterName,
      'squareMeter' => l10n.unitSquareMeterName,
      'hectare' => l10n.unitHectareName,
      'squareKilometer' => l10n.unitSquareKilometerName,
      'milliliter' => l10n.unitMilliliterName,
      'liter' => l10n.unitLiterName,
      'cubicMeter' => l10n.unitCubicMeterName,
      'gallon' => l10n.unitGallonName,
      _ => unit.name,
    };
  }

  String unitSymbol(MeasurementUnit unit) {
    return switch (unit.id) {
      'ton' => l10n.unitTonSymbol,
      _ => unit.symbol,
    };
  }

  String unitDisplayLabel(MeasurementUnit unit) {
    return '${unitName(unit)} (${unitSymbol(unit)})';
  }

  String presetChipLabel(QuickPreset preset) {
    final String valueText =
        '${NumberFormatter.format(preset.value)} ${unitSymbol(preset.unit)}';
    final String? presetTitle = _presetTitle(preset);
    if (presetTitle == null || presetTitle == valueText) {
      return valueText;
    }
    return '$presetTitle ($valueText)';
  }

  String? formatOutput(ConversionOutcome? outcome) {
    if (outcome is! ConversionSuccess) {
      return null;
    }
    return '${NumberFormatter.format(outcome.outputValue)} ${unitSymbol(outcome.toUnit)}';
  }

  String? errorMessage(
    ConversionOutcome? outcome, {
    required UnitCategory category,
    required MeasurementUnit fromUnit,
  }) {
    if (outcome is! ConversionFailure) {
      return null;
    }

    return switch (outcome.errorType) {
      ConversionErrorType.invalidNumber => l10n.errorInvalidNumber,
      ConversionErrorType.overflow => l10n.errorOverflow,
      ConversionErrorType.negativeNotAllowed => l10n.errorNegativeNotAllowed(
        categoryLabel(category),
      ),
      ConversionErrorType.unsupportedUnit => l10n.errorUnsupportedUnit(
        categoryLabel(category).toLowerCase(),
      ),
      ConversionErrorType.belowAbsoluteZero => _belowAbsoluteZeroMessage(
        fromUnit,
      ),
    };
  }

  String formatFormula({
    required String rawFormula,
    required MeasurementUnit fromUnit,
    required MeasurementUnit toUnit,
  }) {
    String result = _replaceSymbolToken(
      rawFormula,
      fromUnit.symbol,
      unitSymbol(fromUnit),
    );
    if (toUnit.symbol != fromUnit.symbol) {
      result = _replaceSymbolToken(result, toUnit.symbol, unitSymbol(toUnit));
    }
    return result;
  }

  String formatExpression(ConversionSuccess outcome) {
    return _formatEquation(
      inputValue: outcome.inputValue,
      fromUnit: outcome.fromUnit,
      outputValue: outcome.outputValue,
      toUnit: outcome.toUnit,
    );
  }

  String formatHistorySummary(ConversionHistoryEntry entry) {
    return _formatEquation(
      inputValue: entry.inputValue,
      fromUnit: entry.fromUnit,
      outputValue: entry.outputValue,
      toUnit: entry.toUnit,
    );
  }

  String _formatEquation({
    required double inputValue,
    required MeasurementUnit fromUnit,
    required double outputValue,
    required MeasurementUnit toUnit,
  }) {
    final String inputText =
        '${NumberFormatter.formatExact(inputValue)} ${unitSymbol(fromUnit)}';
    final String outputText =
        '${NumberFormatter.format(outputValue)} ${unitSymbol(toUnit)}';
    return '$inputText = $outputText';
  }

  String? _presetTitle(QuickPreset preset) {
    return switch (preset.id) {
      'freezing' => l10n.presetFreezing,
      'roomTemp' => l10n.presetRoomTemp,
      'bodyTemp' => l10n.presetBodyTemp,
      'boiling' => l10n.presetBoiling,
      null => null,
      _ => preset.label,
    };
  }

  String _belowAbsoluteZeroMessage(MeasurementUnit fromUnit) {
    return switch (fromUnit.id) {
      'celsius' => l10n.errorBelowAbsoluteZeroCelsius,
      'fahrenheit' => l10n.errorBelowAbsoluteZeroFahrenheit,
      'kelvin' => l10n.errorBelowAbsoluteZeroKelvin,
      _ => l10n.errorBelowAbsoluteZeroGeneric,
    };
  }

  String _replaceSymbolToken(
    String formula,
    String originalSymbol,
    String localizedSymbol,
  ) {
    if (originalSymbol == localizedSymbol) {
      return formula;
    }
    return formula
        .split(' ')
        .map(
          (String token) => token == originalSymbol ? localizedSymbol : token,
        )
        .join(' ');
  }
}

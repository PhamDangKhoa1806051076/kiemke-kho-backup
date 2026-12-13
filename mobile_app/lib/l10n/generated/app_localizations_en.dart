// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Quick Unit Converter';

  @override
  String get switchToLightTheme => 'Switch to light theme';

  @override
  String get switchToDarkTheme => 'Switch to dark theme';

  @override
  String get changeLanguageTooltip => 'Change language';

  @override
  String get categoryTemperature => 'Temperature';

  @override
  String get categoryMass => 'Mass';

  @override
  String get categoryLength => 'Length';

  @override
  String get categoryArea => 'Area';

  @override
  String get categoryVolume => 'Volume';

  @override
  String get unitCelsiusName => 'Celsius';

  @override
  String get unitFahrenheitName => 'Fahrenheit';

  @override
  String get unitKelvinName => 'Kelvin';

  @override
  String get unitMilligramName => 'Milligram';

  @override
  String get unitGramName => 'Gram';

  @override
  String get unitKilogramName => 'Kilogram';

  @override
  String get unitTonName => 'Metric ton';

  @override
  String get unitTonSymbol => 't';

  @override
  String get unitPoundName => 'Pound';

  @override
  String get unitOunceName => 'Ounce';

  @override
  String get unitMillimeterName => 'Millimeter';

  @override
  String get unitCentimeterName => 'Centimeter';

  @override
  String get unitMeterName => 'Meter';

  @override
  String get unitKilometerName => 'Kilometer';

  @override
  String get unitInchName => 'Inch';

  @override
  String get unitFootName => 'Foot';

  @override
  String get unitSquareCentimeterName => 'Square centimeter';

  @override
  String get unitSquareMeterName => 'Square meter';

  @override
  String get unitHectareName => 'Hectare';

  @override
  String get unitSquareKilometerName => 'Square kilometer';

  @override
  String get unitMilliliterName => 'Milliliter';

  @override
  String get unitLiterName => 'Liter';

  @override
  String get unitCubicMeterName => 'Cubic meter';

  @override
  String get unitGallonName => 'Gallon';

  @override
  String get presetFreezing => 'Freezing';

  @override
  String get presetRoomTemp => 'Room temp';

  @override
  String get presetBodyTemp => 'Body temp';

  @override
  String get presetBoiling => 'Boiling';

  @override
  String get fromUnitLabel => 'From unit';

  @override
  String get toUnitLabel => 'To unit';

  @override
  String get swapUnitsTooltip => 'Swap units';

  @override
  String inputValueLabel(String unitName) {
    return 'Enter value ($unitName)';
  }

  @override
  String get inputValueHint => 'Example: 37';

  @override
  String get clearValueTooltip => 'Clear value';

  @override
  String get invalidValueTitle => 'Invalid value';

  @override
  String get invalidValueHint =>
      'Please check the value in the input field above.';

  @override
  String resultLabel(String unitName) {
    return 'Result ($unitName)';
  }

  @override
  String get emptyResultPrompt =>
      'Enter a value above to see the result immediately';

  @override
  String get copyResultTooltip => 'Copy result';

  @override
  String get copyExpressionTooltip => 'Copy full equation';

  @override
  String get saveHistoryTooltip => 'Save to history';

  @override
  String formulaLabel(String formula) {
    return 'Formula: $formula';
  }

  @override
  String get quickCompareHeader => 'Other units';

  @override
  String get quickPresetsHeader => 'Quick presets';

  @override
  String get recentHistoryHeader => 'Recent history';

  @override
  String get clearAllButton => 'Clear all';

  @override
  String get clearUnpinnedButton => 'Clear unpinned';

  @override
  String get historySearchHint => 'Search history...';

  @override
  String get historyFilterAll => 'All';

  @override
  String get historyFilterPinned => 'Pinned';

  @override
  String get emptyHistoryMessage =>
      'No history yet. Tap the save icon (or Done on the keyboard) to save a conversion.';

  @override
  String get emptyFilteredHistoryMessage => 'No matching history entries.';

  @override
  String pinHistoryItemTooltip(String summary) {
    return 'Pin $summary';
  }

  @override
  String unpinHistoryItemTooltip(String summary) {
    return 'Unpin $summary';
  }

  @override
  String copyHistoryItemTooltip(String summary) {
    return 'Copy $summary';
  }

  @override
  String deleteHistoryItemTooltip(String summary) {
    return 'Delete item $summary';
  }

  @override
  String copiedFeedback(String value) {
    return 'Copied: $value';
  }

  @override
  String get savedToHistoryFeedback => 'Saved to history';

  @override
  String get deletedHistoryFeedback => 'Removed from history';

  @override
  String get clearedHistoryFeedback => 'Cleared history';

  @override
  String get undoAction => 'Undo';

  @override
  String get errorInvalidNumber => 'Please enter a valid number';

  @override
  String get errorOverflow =>
      'Value is too large and exceeds calculation limits';

  @override
  String errorNegativeNotAllowed(String category) {
    return '$category cannot be negative';
  }

  @override
  String errorUnsupportedUnit(String category) {
    return 'Unsupported $category unit';
  }

  @override
  String get errorBelowAbsoluteZeroCelsius =>
      'Temperature cannot be below -273.15 °C (absolute zero)';

  @override
  String get errorBelowAbsoluteZeroFahrenheit =>
      'Temperature cannot be below -459.67 °F (absolute zero)';

  @override
  String get errorBelowAbsoluteZeroKelvin =>
      'Kelvin temperature cannot be below 0 K';

  @override
  String get errorBelowAbsoluteZeroGeneric =>
      'Temperature is below absolute zero';
}

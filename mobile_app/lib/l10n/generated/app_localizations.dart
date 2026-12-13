import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// Application title shown in the app bar and system task switcher.
  ///
  /// In en, this message translates to:
  /// **'Quick Unit Converter'**
  String get appTitle;

  /// Tooltip for switching from dark mode to light mode.
  ///
  /// In en, this message translates to:
  /// **'Switch to light theme'**
  String get switchToLightTheme;

  /// Tooltip for switching from light mode to dark mode.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark theme'**
  String get switchToDarkTheme;

  /// Tooltip for the app bar language selector button.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get changeLanguageTooltip;

  /// Display label for the temperature category.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get categoryTemperature;

  /// Display label for the mass category.
  ///
  /// In en, this message translates to:
  /// **'Mass'**
  String get categoryMass;

  /// Display label for the length category.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get categoryLength;

  /// Display label for the area category.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get categoryArea;

  /// Display label for the volume category.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get categoryVolume;

  /// Localized name for Celsius.
  ///
  /// In en, this message translates to:
  /// **'Celsius'**
  String get unitCelsiusName;

  /// Localized name for Fahrenheit.
  ///
  /// In en, this message translates to:
  /// **'Fahrenheit'**
  String get unitFahrenheitName;

  /// Localized name for Kelvin.
  ///
  /// In en, this message translates to:
  /// **'Kelvin'**
  String get unitKelvinName;

  /// Localized name for Milligram.
  ///
  /// In en, this message translates to:
  /// **'Milligram'**
  String get unitMilligramName;

  /// Localized name for Gram.
  ///
  /// In en, this message translates to:
  /// **'Gram'**
  String get unitGramName;

  /// Localized name for Kilogram.
  ///
  /// In en, this message translates to:
  /// **'Kilogram'**
  String get unitKilogramName;

  /// Localized name for Metric ton.
  ///
  /// In en, this message translates to:
  /// **'Metric ton'**
  String get unitTonName;

  /// Localized symbol for Metric ton.
  ///
  /// In en, this message translates to:
  /// **'t'**
  String get unitTonSymbol;

  /// Localized name for Pound.
  ///
  /// In en, this message translates to:
  /// **'Pound'**
  String get unitPoundName;

  /// Localized name for Ounce.
  ///
  /// In en, this message translates to:
  /// **'Ounce'**
  String get unitOunceName;

  /// Localized name for Millimeter.
  ///
  /// In en, this message translates to:
  /// **'Millimeter'**
  String get unitMillimeterName;

  /// Localized name for Centimeter.
  ///
  /// In en, this message translates to:
  /// **'Centimeter'**
  String get unitCentimeterName;

  /// Localized name for Meter.
  ///
  /// In en, this message translates to:
  /// **'Meter'**
  String get unitMeterName;

  /// Localized name for Kilometer.
  ///
  /// In en, this message translates to:
  /// **'Kilometer'**
  String get unitKilometerName;

  /// Localized name for Inch.
  ///
  /// In en, this message translates to:
  /// **'Inch'**
  String get unitInchName;

  /// Localized name for Foot.
  ///
  /// In en, this message translates to:
  /// **'Foot'**
  String get unitFootName;

  /// Localized name for Square centimeter.
  ///
  /// In en, this message translates to:
  /// **'Square centimeter'**
  String get unitSquareCentimeterName;

  /// Localized name for Square meter.
  ///
  /// In en, this message translates to:
  /// **'Square meter'**
  String get unitSquareMeterName;

  /// Localized name for Hectare.
  ///
  /// In en, this message translates to:
  /// **'Hectare'**
  String get unitHectareName;

  /// Localized name for Square kilometer.
  ///
  /// In en, this message translates to:
  /// **'Square kilometer'**
  String get unitSquareKilometerName;

  /// Localized name for Milliliter.
  ///
  /// In en, this message translates to:
  /// **'Milliliter'**
  String get unitMilliliterName;

  /// Localized name for Liter.
  ///
  /// In en, this message translates to:
  /// **'Liter'**
  String get unitLiterName;

  /// Localized name for Cubic meter.
  ///
  /// In en, this message translates to:
  /// **'Cubic meter'**
  String get unitCubicMeterName;

  /// Localized name for Gallon.
  ///
  /// In en, this message translates to:
  /// **'Gallon'**
  String get unitGallonName;

  /// Quick preset label for 0 degrees Celsius.
  ///
  /// In en, this message translates to:
  /// **'Freezing'**
  String get presetFreezing;

  /// Quick preset label for 25 degrees Celsius.
  ///
  /// In en, this message translates to:
  /// **'Room temp'**
  String get presetRoomTemp;

  /// Quick preset label for 37 degrees Celsius.
  ///
  /// In en, this message translates to:
  /// **'Body temp'**
  String get presetBodyTemp;

  /// Quick preset label for 100 degrees Celsius.
  ///
  /// In en, this message translates to:
  /// **'Boiling'**
  String get presetBoiling;

  /// Label for the source unit dropdown.
  ///
  /// In en, this message translates to:
  /// **'From unit'**
  String get fromUnitLabel;

  /// Label for the target unit dropdown.
  ///
  /// In en, this message translates to:
  /// **'To unit'**
  String get toUnitLabel;

  /// Tooltip for the button that swaps source and target units.
  ///
  /// In en, this message translates to:
  /// **'Swap units'**
  String get swapUnitsTooltip;

  /// Input field label showing the active source unit name.
  ///
  /// In en, this message translates to:
  /// **'Enter value ({unitName})'**
  String inputValueLabel(String unitName);

  /// Hint text inside the numeric input field.
  ///
  /// In en, this message translates to:
  /// **'Example: 37'**
  String get inputValueHint;

  /// Tooltip for the button that clears the input field.
  ///
  /// In en, this message translates to:
  /// **'Clear value'**
  String get clearValueTooltip;

  /// Header inside the result card when input validation fails.
  ///
  /// In en, this message translates to:
  /// **'Invalid value'**
  String get invalidValueTitle;

  /// Helper message inside the result card when input validation fails.
  ///
  /// In en, this message translates to:
  /// **'Please check the value in the input field above.'**
  String get invalidValueHint;

  /// Header above the converted output showing the target unit name.
  ///
  /// In en, this message translates to:
  /// **'Result ({unitName})'**
  String resultLabel(String unitName);

  /// Prompt displayed in the result card before any value is entered.
  ///
  /// In en, this message translates to:
  /// **'Enter a value above to see the result immediately'**
  String get emptyResultPrompt;

  /// Tooltip for the copy result icon button.
  ///
  /// In en, this message translates to:
  /// **'Copy result'**
  String get copyResultTooltip;

  /// Tooltip for copying the complete conversion expression.
  ///
  /// In en, this message translates to:
  /// **'Copy full equation'**
  String get copyExpressionTooltip;

  /// Tooltip for the save to history icon button.
  ///
  /// In en, this message translates to:
  /// **'Save to history'**
  String get saveHistoryTooltip;

  /// Formula row label displaying the conversion formula.
  ///
  /// In en, this message translates to:
  /// **'Formula: {formula}'**
  String formulaLabel(String formula);

  /// Section header for live multi-unit conversion comparison.
  ///
  /// In en, this message translates to:
  /// **'Other units'**
  String get quickCompareHeader;

  /// Section header for quick reference presets.
  ///
  /// In en, this message translates to:
  /// **'Quick presets'**
  String get quickPresetsHeader;

  /// Section header for recent conversion history.
  ///
  /// In en, this message translates to:
  /// **'Recent history'**
  String get recentHistoryHeader;

  /// Button label to clear all conversion history.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAllButton;

  /// Button label to clear unpinned conversion history entries.
  ///
  /// In en, this message translates to:
  /// **'Clear unpinned'**
  String get clearUnpinnedButton;

  /// Placeholder text for the history search input.
  ///
  /// In en, this message translates to:
  /// **'Search history...'**
  String get historySearchHint;

  /// Filter chip label to display all history entries.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyFilterAll;

  /// Filter chip label to display pinned history entries.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get historyFilterPinned;

  /// Message shown when conversion history is empty.
  ///
  /// In en, this message translates to:
  /// **'No history yet. Tap the save icon (or Done on the keyboard) to save a conversion.'**
  String get emptyHistoryMessage;

  /// Message shown when history filters return no matches.
  ///
  /// In en, this message translates to:
  /// **'No matching history entries.'**
  String get emptyFilteredHistoryMessage;

  /// Accessible tooltip for pinning a specific history entry.
  ///
  /// In en, this message translates to:
  /// **'Pin {summary}'**
  String pinHistoryItemTooltip(String summary);

  /// Accessible tooltip for unpinning a specific history entry.
  ///
  /// In en, this message translates to:
  /// **'Unpin {summary}'**
  String unpinHistoryItemTooltip(String summary);

  /// Accessible tooltip for copying a specific history entry.
  ///
  /// In en, this message translates to:
  /// **'Copy {summary}'**
  String copyHistoryItemTooltip(String summary);

  /// Accessible tooltip for removing a specific history entry.
  ///
  /// In en, this message translates to:
  /// **'Delete item {summary}'**
  String deleteHistoryItemTooltip(String summary);

  /// Snackbar feedback after copying a conversion result.
  ///
  /// In en, this message translates to:
  /// **'Copied: {value}'**
  String copiedFeedback(String value);

  /// Snackbar feedback after saving a conversion to history.
  ///
  /// In en, this message translates to:
  /// **'Saved to history'**
  String get savedToHistoryFeedback;

  /// Snackbar feedback after removing a history entry.
  ///
  /// In en, this message translates to:
  /// **'Removed from history'**
  String get deletedHistoryFeedback;

  /// Snackbar feedback after clearing history entries.
  ///
  /// In en, this message translates to:
  /// **'Cleared history'**
  String get clearedHistoryFeedback;

  /// Snackbar action label to restore deleted history entries.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoAction;

  /// Validation error when the input cannot be parsed as a finite number.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number'**
  String get errorInvalidNumber;

  /// Validation error when the conversion overflows double precision.
  ///
  /// In en, this message translates to:
  /// **'Value is too large and exceeds calculation limits'**
  String get errorOverflow;

  /// Validation error when a negative value is entered for mass or length.
  ///
  /// In en, this message translates to:
  /// **'{category} cannot be negative'**
  String errorNegativeNotAllowed(String category);

  /// Validation error when a unit does not belong to the active category.
  ///
  /// In en, this message translates to:
  /// **'Unsupported {category} unit'**
  String errorUnsupportedUnit(String category);

  /// Validation error for Celsius temperatures below absolute zero.
  ///
  /// In en, this message translates to:
  /// **'Temperature cannot be below -273.15 °C (absolute zero)'**
  String get errorBelowAbsoluteZeroCelsius;

  /// Validation error for Fahrenheit temperatures below absolute zero.
  ///
  /// In en, this message translates to:
  /// **'Temperature cannot be below -459.67 °F (absolute zero)'**
  String get errorBelowAbsoluteZeroFahrenheit;

  /// Validation error for Kelvin temperatures below 0 K.
  ///
  /// In en, this message translates to:
  /// **'Kelvin temperature cannot be below 0 K'**
  String get errorBelowAbsoluteZeroKelvin;

  /// Fallback validation error for temperatures below absolute zero.
  ///
  /// In en, this message translates to:
  /// **'Temperature is below absolute zero'**
  String get errorBelowAbsoluteZeroGeneric;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

import 'package:flutter/foundation.dart';
import 'package:stocktaking_app/data/repositories/preferences_repository.dart';
import 'package:stocktaking_app/domain/converters/converter_registry.dart';
import 'package:stocktaking_app/domain/converters/unit_converter.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';
import 'package:stocktaking_app/domain/services/number_formatter.dart';

typedef Clock = DateTime Function();

final class ConverterViewModel extends ChangeNotifier {
  ConverterViewModel({
    required this._registry,
    required this._historyRepository,
    Clock? clock,
  }) : _clock = clock ?? DateTime.now {
    final UnitConverter initialConverter = _registry.converterFor(
      _selectedCategory,
    );
    _fromUnit = initialConverter.defaultFromUnit;
    _toUnit = initialConverter.defaultToUnit;
  }

  static const int maxHistoryEntries = 10;

  final ConverterRegistry _registry;
  final ConversionHistoryRepository _historyRepository;
  final Clock _clock;

  UnitCategory _selectedCategory = UnitCategory.temperature;
  late MeasurementUnit _fromUnit;
  late MeasurementUnit _toUnit;
  String _rawInput = '';
  ConversionOutcome? _outcome;
  List<ConversionHistoryEntry> _history = const <ConversionHistoryEntry>[];

  UnitCategory get selectedCategory => _selectedCategory;

  List<UnitCategory> get categories => _registry.categories;

  List<MeasurementUnit> get availableUnits => _activeConverter.units;

  List<QuickPreset> get presets => _activeConverter.presets;

  MeasurementUnit get fromUnit => _fromUnit;

  MeasurementUnit get toUnit => _toUnit;

  String get rawInput => _rawInput;

  ConversionOutcome? get outcome => _outcome;

  List<ConversionHistoryEntry> get history => _history;

  bool get allowsSignedInput => _selectedCategory == UnitCategory.temperature;

  bool get hasValidResult => _outcome is ConversionSuccess;

  String get formula =>
      _activeConverter.describeFormula(from: _fromUnit, to: _toUnit);

  String? get formattedOutput {
    final ConversionOutcome? current = _outcome;
    if (current is! ConversionSuccess) {
      return null;
    }
    return '${NumberFormatter.format(current.outputValue)} ${current.toUnit.symbol}';
  }

  String? get errorMessage {
    final ConversionOutcome? current = _outcome;
    if (current is! ConversionFailure) {
      return null;
    }
    return current.message;
  }

  UnitConverter get _activeConverter =>
      _registry.converterFor(_selectedCategory);

  Future<void> initialize() async {
    try {
      final List<ConversionHistoryEntry> loaded = await _historyRepository
          .loadHistory();
      _history = List<ConversionHistoryEntry>.unmodifiable(
        loaded
            .where((ConversionHistoryEntry entry) => entry.hasFiniteValues)
            .take(maxHistoryEntries),
      );
    } catch (error, stackTrace) {
      debugPrint('ConverterViewModel.initialize failed: $error\n$stackTrace');
      _history = const <ConversionHistoryEntry>[];
    }
    notifyListeners();
  }

  void selectCategory(UnitCategory category) {
    if (category == _selectedCategory) {
      return;
    }

    final bool previousAllowedSigned = allowsSignedInput;
    _selectedCategory = category;
    final UnitConverter converter = _activeConverter;
    _fromUnit = converter.defaultFromUnit;
    _toUnit = converter.defaultToUnit;

    if (previousAllowedSigned &&
        !allowsSignedInput &&
        _startsWithNegativeSign(_rawInput)) {
      _rawInput = '';
      _outcome = null;
    } else {
      _recompute();
    }
    notifyListeners();
  }

  void selectFromUnit(MeasurementUnit unit) {
    if (unit == _fromUnit || unit.category != _selectedCategory) {
      return;
    }

    if (unit == _toUnit) {
      _toUnit = _fromUnit;
    }
    _fromUnit = unit;
    _recompute();
    notifyListeners();
  }

  void selectToUnit(MeasurementUnit unit) {
    if (unit == _toUnit || unit.category != _selectedCategory) {
      return;
    }

    if (unit == _fromUnit) {
      _fromUnit = _toUnit;
    }
    _toUnit = unit;
    _recompute();
    notifyListeners();
  }

  void swapUnits() {
    if (_fromUnit == _toUnit) {
      return;
    }
    final MeasurementUnit previousFrom = _fromUnit;
    _fromUnit = _toUnit;
    _toUnit = previousFrom;
    _recompute();
    notifyListeners();
  }

  void updateInput(String text) {
    if (text == _rawInput) {
      return;
    }
    _rawInput = text;
    _recompute();
    notifyListeners();
  }

  void applyPreset(QuickPreset preset) {
    if (preset.unit.category != _selectedCategory) {
      return;
    }

    _fromUnit = preset.unit;
    if (_toUnit == _fromUnit) {
      _toUnit = _findAlternativeUnit(_fromUnit);
    }
    _rawInput = NumberFormatter.formatExact(preset.value);
    _recompute();
    notifyListeners();
  }

  void clearInput() {
    if (_rawInput.isEmpty && _outcome == null) {
      return;
    }
    _rawInput = '';
    _outcome = null;
    notifyListeners();
  }

  Future<bool> saveCurrentToHistory() async {
    final ConversionOutcome? current = _outcome;
    if (current is! ConversionSuccess) {
      return false;
    }
    if (!current.inputValue.isFinite || !current.outputValue.isFinite) {
      return false;
    }

    final String trimmedInput = _rawInput.trim();
    final ConversionHistoryEntry entry = ConversionHistoryEntry(
      category: _selectedCategory,
      inputValue: current.inputValue,
      fromUnit: current.fromUnit,
      outputValue: current.outputValue,
      toUnit: current.toUnit,
      timestamp: _clock(),
      rawInput: trimmedInput.isEmpty
          ? NumberFormatter.formatExact(current.inputValue)
          : trimmedInput,
    );

    final List<ConversionHistoryEntry> nextEntries = <ConversionHistoryEntry>[
      entry,
    ];
    for (final ConversionHistoryEntry item in _history) {
      if (nextEntries.length >= maxHistoryEntries) {
        break;
      }
      if (!_isSameConversion(item, entry)) {
        nextEntries.add(item);
      }
    }

    _history = List<ConversionHistoryEntry>.unmodifiable(nextEntries);
    notifyListeners();
    await _persistHistory();
    return true;
  }

  Future<void> removeHistoryAt(int index) async {
    if (index < 0 || index >= _history.length) {
      return;
    }

    final List<ConversionHistoryEntry> updated =
        List<ConversionHistoryEntry>.of(_history)..removeAt(index);
    _history = List<ConversionHistoryEntry>.unmodifiable(updated);
    notifyListeners();
    await _persistHistory();
  }

  Future<void> clearHistory() async {
    if (_history.isEmpty) {
      return;
    }

    _history = const <ConversionHistoryEntry>[];
    notifyListeners();
    await _persistHistory();
  }

  void restoreHistoryEntry(ConversionHistoryEntry entry) {
    if (!entry.hasFiniteValues) {
      return;
    }

    _selectedCategory = entry.category;
    _fromUnit = entry.fromUnit;
    _toUnit = entry.toUnit;
    final String? savedRawInput = entry.rawInput?.trim();
    _rawInput = (savedRawInput != null && savedRawInput.isNotEmpty)
        ? savedRawInput
        : NumberFormatter.formatExact(entry.inputValue);
    _recompute();
    notifyListeners();
  }

  Future<void> _persistHistory() async {
    try {
      await _historyRepository.saveHistory(_history);
    } catch (error, stackTrace) {
      debugPrint(
        'ConverterViewModel._persistHistory failed: $error\n$stackTrace',
      );
    }
  }

  void _recompute() {
    final String trimmed = _rawInput.trim();
    if (trimmed.isEmpty || _isIncompleteSignedInput(trimmed)) {
      _outcome = null;
      return;
    }

    _outcome = _registry.convertText(
      category: _selectedCategory,
      rawInput: _rawInput,
      from: _fromUnit,
      to: _toUnit,
    );
  }

  bool _isIncompleteSignedInput(String trimmed) {
    return allowsSignedInput && trimmed == '-';
  }

  bool _startsWithNegativeSign(String input) {
    return input.trimLeft().startsWith('-');
  }

  MeasurementUnit _findAlternativeUnit(MeasurementUnit excluded) {
    for (final MeasurementUnit unit in _activeConverter.units) {
      if (unit != excluded) {
        return unit;
      }
    }
    return excluded;
  }

  bool _isSameConversion(ConversionHistoryEntry a, ConversionHistoryEntry b) {
    return a.category == b.category &&
        a.fromUnit == b.fromUnit &&
        a.toUnit == b.toUnit &&
        a.inputValue == b.inputValue;
  }
}

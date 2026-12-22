import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:stocktaking_app/data/repositories/preferences_repository.dart';
import 'package:stocktaking_app/domain/converters/converter_registry.dart';
import 'package:stocktaking_app/domain/converters/unit_converter.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/converter_selection.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';
import 'package:stocktaking_app/domain/services/number_formatter.dart';

typedef Clock = DateTime Function();

final class ConverterViewModel extends ChangeNotifier {
  ConverterViewModel({
    required this._registry,
    required this._historyRepository,
    this._selectionRepository,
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
  final ConverterSelectionRepository? _selectionRepository;
  final Clock _clock;

  UnitCategory _selectedCategory = UnitCategory.temperature;
  late MeasurementUnit _fromUnit;
  late MeasurementUnit _toUnit;
  String _rawInput = '';
  ConversionOutcome? _outcome;
  List<ConversionSuccess> _alternativeConversions = const <ConversionSuccess>[];
  List<ConversionHistoryEntry> _history = const <ConversionHistoryEntry>[];

  UnitCategory get selectedCategory => _selectedCategory;

  List<UnitCategory> get categories => _registry.categories;

  List<MeasurementUnit> get availableUnits => _activeConverter.units;

  List<QuickPreset> get presets => _activeConverter.presets;

  MeasurementUnit get fromUnit => _fromUnit;

  MeasurementUnit get toUnit => _toUnit;

  String get rawInput => _rawInput;

  ConversionOutcome? get outcome => _outcome;

  List<ConversionSuccess> get alternativeConversions => _alternativeConversions;

  List<ConversionHistoryEntry> get history => _history;

  bool get hasUnpinnedHistory =>
      _history.any((ConversionHistoryEntry entry) => !entry.isPinned);

  bool get hasPinnedHistory =>
      _history.any((ConversionHistoryEntry entry) => entry.isPinned);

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
    await Future.wait<void>(<Future<void>>[
      _loadInitialHistory(),
      _loadInitialSelection(),
    ]);
    notifyListeners();
  }

  Future<void> _loadInitialHistory() async {
    try {
      final List<ConversionHistoryEntry> loaded = await _historyRepository
          .loadHistory();
      _history = _normalizeHistory(loaded);
    } catch (error, stackTrace) {
      debugPrint('ConverterViewModel.initialize failed: $error\n$stackTrace');
      _history = const <ConversionHistoryEntry>[];
    }
  }

  Future<void> _loadInitialSelection() async {
    final ConverterSelectionRepository? repository = _selectionRepository;
    if (repository == null) {
      return;
    }
    try {
      final ConverterSelection? saved = await repository.loadSelection();
      if (saved == null) {
        return;
      }
      final List<MeasurementUnit> units = _registry
          .converterFor(saved.category)
          .units;
      if (!units.contains(saved.fromUnit) ||
          !units.contains(saved.toUnit) ||
          saved.fromUnit == saved.toUnit) {
        return;
      }
      _selectedCategory = saved.category;
      _fromUnit = saved.fromUnit;
      _toUnit = saved.toUnit;
      _recompute();
    } catch (error, stackTrace) {
      debugPrint(
        'ConverterViewModel._loadInitialSelection failed: $error\n$stackTrace',
      );
    }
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
      _alternativeConversions = const <ConversionSuccess>[];
    } else {
      _recompute();
    }
    notifyListeners();
    _scheduleSelectionPersistence();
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
    _scheduleSelectionPersistence();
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
    _scheduleSelectionPersistence();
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
    _scheduleSelectionPersistence();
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
    _scheduleSelectionPersistence();
  }

  void clearInput() {
    if (_rawInput.isEmpty &&
        _outcome == null &&
        _alternativeConversions.isEmpty) {
      return;
    }
    _rawInput = '';
    _outcome = null;
    _alternativeConversions = const <ConversionSuccess>[];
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
    final bool wasPinned = _history.any(
      (ConversionHistoryEntry item) =>
          item.isPinned &&
          item.category == _selectedCategory &&
          item.fromUnit == current.fromUnit &&
          item.toUnit == current.toUnit &&
          item.inputValue == current.inputValue,
    );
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
      isPinned: wasPinned,
    );

    final List<ConversionHistoryEntry> deduped = _history
        .where((ConversionHistoryEntry item) => !_isSameConversion(item, entry))
        .toList(growable: false);
    _history = _normalizeHistory(<ConversionHistoryEntry>[entry, ...deduped]);
    notifyListeners();
    await _persistHistory();
    return true;
  }

  Future<void> toggleHistoryPin(int index) async {
    if (index < 0 || index >= _history.length) {
      return;
    }

    final ConversionHistoryEntry target = _history[index];
    final ConversionHistoryEntry toggled = target.copyWith(
      isPinned: !target.isPinned,
    );
    final List<ConversionHistoryEntry> withoutTarget =
        List<ConversionHistoryEntry>.of(_history)..removeAt(index);

    final List<ConversionHistoryEntry> reordered = toggled.isPinned
        ? <ConversionHistoryEntry>[toggled, ...withoutTarget]
        : <ConversionHistoryEntry>[...withoutTarget, toggled];

    _history = _normalizeHistory(reordered);
    notifyListeners();
    await _persistHistory();
  }

  Future<ConversionHistoryEntry?> removeHistoryAt(int index) async {
    if (index < 0 || index >= _history.length) {
      return null;
    }

    final ConversionHistoryEntry removed = _history[index];
    final List<ConversionHistoryEntry> updated =
        List<ConversionHistoryEntry>.of(_history)..removeAt(index);
    _history = List<ConversionHistoryEntry>.unmodifiable(updated);
    notifyListeners();
    await _persistHistory();
    return removed;
  }

  Future<List<ConversionHistoryEntry>> clearHistory({
    bool includePinned = false,
  }) async {
    if (_history.isEmpty) {
      return const <ConversionHistoryEntry>[];
    }

    final List<ConversionHistoryEntry> previous = _history;
    final List<ConversionHistoryEntry> remaining = includePinned
        ? const <ConversionHistoryEntry>[]
        : List<ConversionHistoryEntry>.unmodifiable(
            _history.where((ConversionHistoryEntry entry) => entry.isPinned),
          );
    if (remaining.length == previous.length) {
      return const <ConversionHistoryEntry>[];
    }

    _history = remaining;
    notifyListeners();
    await _persistHistory();
    return previous;
  }

  Future<void> restoreHistorySnapshot(
    List<ConversionHistoryEntry> snapshot,
  ) async {
    _history = _normalizeHistory(snapshot);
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
    _scheduleSelectionPersistence();
  }

  void _scheduleSelectionPersistence() {
    final ConverterSelectionRepository? repository = _selectionRepository;
    if (repository == null) {
      return;
    }
    unawaited(
      repository
          .saveSelection(
            ConverterSelection(
              category: _selectedCategory,
              fromUnit: _fromUnit,
              toUnit: _toUnit,
            ),
          )
          .catchError((Object error, StackTrace stackTrace) {
            debugPrint(
              'ConverterViewModel.saveSelection failed: $error\n$stackTrace',
            );
          }),
    );
  }

  List<ConversionHistoryEntry> _normalizeHistory(
    Iterable<ConversionHistoryEntry> entries,
  ) {
    final List<ConversionHistoryEntry> pinned = <ConversionHistoryEntry>[];
    final List<ConversionHistoryEntry> unpinned = <ConversionHistoryEntry>[];
    for (final ConversionHistoryEntry entry in entries) {
      if (!entry.hasFiniteValues) {
        continue;
      }
      if (entry.isPinned) {
        pinned.add(entry);
      } else {
        unpinned.add(entry);
      }
    }
    return List<ConversionHistoryEntry>.unmodifiable(
      <ConversionHistoryEntry>[...pinned, ...unpinned].take(maxHistoryEntries),
    );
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
    if (trimmed.isEmpty || _isIncompleteInput(trimmed)) {
      _outcome = null;
      _alternativeConversions = const <ConversionSuccess>[];
      return;
    }

    final ConversionOutcome nextOutcome = _registry.convertText(
      category: _selectedCategory,
      rawInput: _rawInput,
      from: _fromUnit,
      to: _toUnit,
    );
    _outcome = nextOutcome;
    if (nextOutcome is ConversionSuccess) {
      _alternativeConversions = _registry.convertToOtherUnits(
        category: _selectedCategory,
        value: nextOutcome.inputValue,
        from: _fromUnit,
        excludeUnit: _toUnit,
      );
    } else {
      _alternativeConversions = const <ConversionSuccess>[];
    }
  }

  bool _isIncompleteInput(String trimmed) {
    if (trimmed == '.' || trimmed == ',') {
      return true;
    }
    return allowsSignedInput &&
        (trimmed == '-' || trimmed == '-.' || trimmed == '-,');
  }

  bool _startsWithNegativeSign(String input) {
    return input.trimLeft().startsWith('-');
  }

  MeasurementUnit _findAlternativeUnit(MeasurementUnit excluded) {
    final UnitConverter converter = _activeConverter;
    if (converter.defaultFromUnit != excluded) {
      return converter.defaultFromUnit;
    }
    if (converter.defaultToUnit != excluded) {
      return converter.defaultToUnit;
    }
    for (final MeasurementUnit unit in converter.units) {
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

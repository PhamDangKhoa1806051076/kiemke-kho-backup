import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:stocktaking_app/domain/converters/converter_registry.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';

abstract interface class ConversionHistoryRepository {
  Future<List<ConversionHistoryEntry>> loadHistory();

  Future<void> saveHistory(List<ConversionHistoryEntry> entries);
}

abstract interface class ThemePreferenceRepository {
  Future<bool?> loadIsDarkMode();

  Future<void> saveIsDarkMode(bool isDarkMode);
}

final class SharedPreferencesRepository
    implements ConversionHistoryRepository, ThemePreferenceRepository {
  SharedPreferencesRepository({
    required this._preferences,
    required this._registry,
  });

  static const String _historyKey = 'conversion_history_v1';
  static const String _darkModeKey = 'is_dark_mode_v1';
  static const int maxHistoryItems = 10;

  final SharedPreferences _preferences;
  final ConverterRegistry _registry;

  @override
  Future<List<ConversionHistoryEntry>> loadHistory() async {
    final List<String>? encodedItems = _preferences.getStringList(_historyKey);
    if (encodedItems == null || encodedItems.isEmpty) {
      return const <ConversionHistoryEntry>[];
    }

    final List<ConversionHistoryEntry> entries = <ConversionHistoryEntry>[];
    for (final String encoded in encodedItems) {
      final ConversionHistoryEntry? decoded = _decodeEntry(encoded);
      if (decoded != null) {
        entries.add(decoded);
      }
      if (entries.length >= maxHistoryItems) {
        break;
      }
    }
    return List<ConversionHistoryEntry>.unmodifiable(entries);
  }

  @override
  Future<void> saveHistory(List<ConversionHistoryEntry> entries) async {
    final List<String> encoded = entries
        .take(maxHistoryItems)
        .map(_encodeEntry)
        .toList(growable: false);
    await _preferences.setStringList(_historyKey, encoded);
  }

  @override
  Future<bool?> loadIsDarkMode() async {
    if (!_preferences.containsKey(_darkModeKey)) {
      return null;
    }
    return _preferences.getBool(_darkModeKey);
  }

  @override
  Future<void> saveIsDarkMode(bool isDarkMode) async {
    await _preferences.setBool(_darkModeKey, isDarkMode);
  }

  String _encodeEntry(ConversionHistoryEntry entry) {
    final Map<String, Object> payload = <String, Object>{
      'category': entry.category.name,
      'inputValue': entry.inputValue,
      'fromUnitId': entry.fromUnit.id,
      'outputValue': entry.outputValue,
      'toUnitId': entry.toUnit.id,
      'timestamp': entry.timestamp.toIso8601String(),
    };
    return jsonEncode(payload);
  }

  ConversionHistoryEntry? _decodeEntry(String encoded) {
    try {
      final Object? raw = jsonDecode(encoded);
      if (raw is! Map<String, dynamic>) {
        return null;
      }

      final UnitCategory? category = _findCategory(raw['category']);
      if (category == null) {
        return null;
      }

      final num? inputNum = raw['inputValue'] as num?;
      final num? outputNum = raw['outputValue'] as num?;
      final String? fromId = raw['fromUnitId'] as String?;
      final String? toId = raw['toUnitId'] as String?;
      final String? timestampRaw = raw['timestamp'] as String?;

      if (inputNum == null ||
          outputNum == null ||
          fromId == null ||
          toId == null ||
          timestampRaw == null) {
        return null;
      }

      final List<MeasurementUnit> units = _registry
          .converterFor(category)
          .units;
      final MeasurementUnit? fromUnit = _findUnitById(units, fromId);
      final MeasurementUnit? toUnit = _findUnitById(units, toId);
      final DateTime? timestamp = DateTime.tryParse(timestampRaw);

      if (fromUnit == null || toUnit == null || timestamp == null) {
        return null;
      }

      return ConversionHistoryEntry(
        category: category,
        inputValue: inputNum.toDouble(),
        fromUnit: fromUnit,
        outputValue: outputNum.toDouble(),
        toUnit: toUnit,
        timestamp: timestamp,
      );
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  UnitCategory? _findCategory(Object? rawName) {
    if (rawName is! String) {
      return null;
    }
    for (final UnitCategory category in UnitCategory.values) {
      if (category.name == rawName) {
        return category;
      }
    }
    return null;
  }

  MeasurementUnit? _findUnitById(List<MeasurementUnit> units, String id) {
    for (final MeasurementUnit unit in units) {
      if (unit.id == id) {
        return unit;
      }
    }
    return null;
  }
}

import 'dart:convert';

import 'package:flutter/foundation.dart';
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

abstract interface class LocalePreferenceRepository {
  Future<String?> loadLanguageCode();

  Future<void> saveLanguageCode(String languageCode);
}

final class InMemoryPreferencesRepository
    implements
        ConversionHistoryRepository,
        ThemePreferenceRepository,
        LocalePreferenceRepository {
  List<ConversionHistoryEntry> _history = const <ConversionHistoryEntry>[];
  bool? _isDarkMode;
  String? _languageCode;

  @override
  Future<List<ConversionHistoryEntry>> loadHistory() async => _history;

  @override
  Future<void> saveHistory(List<ConversionHistoryEntry> entries) async {
    _history = List<ConversionHistoryEntry>.unmodifiable(
      entries
          .where((ConversionHistoryEntry entry) => entry.hasFiniteValues)
          .take(SharedPreferencesRepository.maxHistoryItems),
    );
  }

  @override
  Future<bool?> loadIsDarkMode() async => _isDarkMode;

  @override
  Future<void> saveIsDarkMode(bool isDarkMode) async {
    _isDarkMode = isDarkMode;
  }

  @override
  Future<String?> loadLanguageCode() async => _languageCode;

  @override
  Future<void> saveLanguageCode(String languageCode) async {
    _languageCode = languageCode;
  }
}

final class SharedPreferencesRepository
    implements
        ConversionHistoryRepository,
        ThemePreferenceRepository,
        LocalePreferenceRepository {
  SharedPreferencesRepository({
    required this._preferences,
    required this._registry,
  });

  static const String _historyKey = 'conversion_history_v1';
  static const String _darkModeKey = 'is_dark_mode_v1';
  static const String _languageCodeKey = 'app_language_code_v1';
  static const int maxHistoryItems = 10;

  final SharedPreferences _preferences;
  final ConverterRegistry _registry;

  @override
  Future<List<ConversionHistoryEntry>> loadHistory() async {
    try {
      final Object? rawValue = _preferences.get(_historyKey);
      if (rawValue is! List<Object?> || rawValue.isEmpty) {
        return const <ConversionHistoryEntry>[];
      }

      final List<ConversionHistoryEntry> entries = <ConversionHistoryEntry>[];
      for (final Object? item in rawValue) {
        if (item is! String) {
          continue;
        }
        final ConversionHistoryEntry? decoded = _decodeEntry(item);
        if (decoded != null) {
          entries.add(decoded);
        }
        if (entries.length >= maxHistoryItems) {
          break;
        }
      }
      return List<ConversionHistoryEntry>.unmodifiable(entries);
    } catch (error, stackTrace) {
      _logStorageError('loadHistory', error, stackTrace);
      return const <ConversionHistoryEntry>[];
    }
  }

  @override
  Future<void> saveHistory(List<ConversionHistoryEntry> entries) async {
    try {
      final List<String> encoded = <String>[];
      for (final ConversionHistoryEntry entry in entries) {
        if (encoded.length >= maxHistoryItems) {
          break;
        }
        if (!entry.hasFiniteValues) {
          continue;
        }
        final String? json = _encodeEntry(entry);
        if (json != null) {
          encoded.add(json);
        }
      }
      await _preferences.setStringList(_historyKey, encoded);
    } catch (error, stackTrace) {
      _logStorageError('saveHistory', error, stackTrace);
    }
  }

  @override
  Future<bool?> loadIsDarkMode() async {
    try {
      final Object? rawValue = _preferences.get(_darkModeKey);
      if (rawValue is bool) {
        return rawValue;
      }
      return null;
    } catch (error, stackTrace) {
      _logStorageError('loadIsDarkMode', error, stackTrace);
      return null;
    }
  }

  @override
  Future<void> saveIsDarkMode(bool isDarkMode) async {
    try {
      await _preferences.setBool(_darkModeKey, isDarkMode);
    } catch (error, stackTrace) {
      _logStorageError('saveIsDarkMode', error, stackTrace);
    }
  }

  @override
  Future<String?> loadLanguageCode() async {
    try {
      final Object? rawValue = _preferences.get(_languageCodeKey);
      if (rawValue is String && rawValue.trim().isNotEmpty) {
        return rawValue.trim();
      }
      return null;
    } catch (error, stackTrace) {
      _logStorageError('loadLanguageCode', error, stackTrace);
      return null;
    }
  }

  @override
  Future<void> saveLanguageCode(String languageCode) async {
    try {
      await _preferences.setString(_languageCodeKey, languageCode);
    } catch (error, stackTrace) {
      _logStorageError('saveLanguageCode', error, stackTrace);
    }
  }

  String? _encodeEntry(ConversionHistoryEntry entry) {
    if (!entry.hasFiniteValues) {
      return null;
    }

    try {
      final Map<String, Object> payload = <String, Object>{
        'category': entry.category.name,
        'inputValue': entry.inputValue,
        'fromUnitId': entry.fromUnit.id,
        'outputValue': entry.outputValue,
        'toUnitId': entry.toUnit.id,
        'timestamp': entry.timestamp.toIso8601String(),
      };
      final String? rawInput = entry.rawInput?.trim();
      if (rawInput != null && rawInput.isNotEmpty) {
        payload['rawInput'] = rawInput;
      }
      return jsonEncode(payload);
    } catch (error, stackTrace) {
      _logStorageError('_encodeEntry', error, stackTrace);
      return null;
    }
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

      final Object? inputRaw = raw['inputValue'];
      final Object? outputRaw = raw['outputValue'];
      final Object? fromId = raw['fromUnitId'];
      final Object? toId = raw['toUnitId'];
      final Object? timestampRaw = raw['timestamp'];

      if (inputRaw is! num ||
          outputRaw is! num ||
          fromId is! String ||
          toId is! String ||
          timestampRaw is! String) {
        return null;
      }

      final double inputValue = inputRaw.toDouble();
      final double outputValue = outputRaw.toDouble();
      if (!inputValue.isFinite || !outputValue.isFinite) {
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

      final Object? rawInputField = raw['rawInput'];
      final String? rawInput =
          rawInputField is String && rawInputField.trim().isNotEmpty
          ? rawInputField.trim()
          : null;

      return ConversionHistoryEntry(
        category: category,
        inputValue: inputValue,
        fromUnit: fromUnit,
        outputValue: outputValue,
        toUnit: toUnit,
        timestamp: timestamp,
        rawInput: rawInput,
      );
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    } on ArgumentError {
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

  void _logStorageError(String operation, Object error, StackTrace stackTrace) {
    debugPrint(
      'SharedPreferencesRepository.$operation failed: $error\n$stackTrace',
    );
  }
}

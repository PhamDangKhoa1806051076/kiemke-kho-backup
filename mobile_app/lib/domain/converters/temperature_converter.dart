import 'package:stocktaking_app/domain/converters/unit_converter.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';

final class TemperatureUnits {
  const TemperatureUnits._();

  static const MeasurementUnit celsius = MeasurementUnit(
    id: 'celsius',
    name: 'Độ C',
    symbol: '°C',
    category: UnitCategory.temperature,
  );

  static const MeasurementUnit fahrenheit = MeasurementUnit(
    id: 'fahrenheit',
    name: 'Độ F',
    symbol: '°F',
    category: UnitCategory.temperature,
  );

  static const MeasurementUnit kelvin = MeasurementUnit(
    id: 'kelvin',
    name: 'Kelvin',
    symbol: 'K',
    category: UnitCategory.temperature,
  );

  static const List<MeasurementUnit> all = <MeasurementUnit>[
    celsius,
    fahrenheit,
    kelvin,
  ];
}

final class TemperatureConverter implements UnitConverter {
  const TemperatureConverter();

  static const double _fahrenheitMultiplier = 1.8;
  static const double _fahrenheitOffset = 32.0;
  static const double _kelvinOffset = 273.15;
  static const double _absoluteZeroCelsius = -273.15;
  static const double _absoluteZeroFahrenheit = -459.67;
  static const double _absoluteZeroKelvin = 0.0;
  static const ConversionFailure _overflowFailure = ConversionFailure(
    errorType: ConversionErrorType.overflow,
    message: 'Giá trị quá lớn, vượt quá giới hạn tính toán',
  );

  static const List<QuickPreset> _presets = <QuickPreset>[
    QuickPreset(
      id: 'freezing',
      label: 'Đóng băng',
      value: 0,
      unit: TemperatureUnits.celsius,
    ),
    QuickPreset(
      id: 'roomTemp',
      label: 'Phòng mát',
      value: 25,
      unit: TemperatureUnits.celsius,
    ),
    QuickPreset(
      id: 'bodyTemp',
      label: 'Thân nhiệt',
      value: 37,
      unit: TemperatureUnits.celsius,
    ),
    QuickPreset(
      id: 'boiling',
      label: 'Nước sôi',
      value: 100,
      unit: TemperatureUnits.celsius,
    ),
  ];

  @override
  UnitCategory get category => UnitCategory.temperature;

  @override
  List<MeasurementUnit> get units => TemperatureUnits.all;

  @override
  List<QuickPreset> get presets => _presets;

  @override
  MeasurementUnit get defaultFromUnit => TemperatureUnits.celsius;

  @override
  MeasurementUnit get defaultToUnit => TemperatureUnits.fahrenheit;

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

    if (!_isSupported(from) || !_isSupported(to)) {
      return const ConversionFailure(
        errorType: ConversionErrorType.unsupportedUnit,
        message: 'Đơn vị nhiệt độ không được hỗ trợ',
      );
    }

    if (_isBelowAbsoluteZero(value, from)) {
      return ConversionFailure(
        errorType: ConversionErrorType.belowAbsoluteZero,
        message: _absoluteZeroMessage(from),
      );
    }

    if (from == to) {
      return ConversionSuccess(
        inputValue: value,
        fromUnit: from,
        outputValue: value,
        toUnit: to,
        formula: describeFormula(from: from, to: to),
      );
    }

    final double celsiusValue = _toCelsius(value, from);
    if (!celsiusValue.isFinite) {
      return _overflowFailure;
    }

    final double converted = _fromCelsius(celsiusValue, to);
    if (!converted.isFinite) {
      return _overflowFailure;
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
      return '${to.symbol} = ${from.symbol}';
    }

    return switch ((from.id, to.id)) {
      ('celsius', 'fahrenheit') => '°F = °C × 1.8 + 32',
      ('fahrenheit', 'celsius') => '°C = (°F − 32) ÷ 1.8',
      ('celsius', 'kelvin') => 'K = °C + 273.15',
      ('kelvin', 'celsius') => '°C = K − 273.15',
      ('fahrenheit', 'kelvin') => 'K = (°F − 32) ÷ 1.8 + 273.15',
      ('kelvin', 'fahrenheit') => '°F = (K − 273.15) × 1.8 + 32',
      _ => '${from.symbol} → ${to.symbol}',
    };
  }

  bool _isSupported(MeasurementUnit unit) {
    return unit == TemperatureUnits.celsius ||
        unit == TemperatureUnits.fahrenheit ||
        unit == TemperatureUnits.kelvin;
  }

  bool _isBelowAbsoluteZero(double value, MeasurementUnit unit) {
    return switch (unit.id) {
      'celsius' => value < _absoluteZeroCelsius,
      'fahrenheit' => value < _absoluteZeroFahrenheit,
      'kelvin' => value < _absoluteZeroKelvin,
      _ => false,
    };
  }

  double _toCelsius(double value, MeasurementUnit unit) {
    return switch (unit.id) {
      'celsius' => value,
      'fahrenheit' => (value - _fahrenheitOffset) / _fahrenheitMultiplier,
      'kelvin' => value - _kelvinOffset,
      _ => throw ArgumentError.value(
        unit,
        'unit',
        'Unsupported temperature unit',
      ),
    };
  }

  double _fromCelsius(double celsius, MeasurementUnit unit) {
    return switch (unit.id) {
      'celsius' => celsius,
      'fahrenheit' => celsius * _fahrenheitMultiplier + _fahrenheitOffset,
      'kelvin' => celsius + _kelvinOffset,
      _ => throw ArgumentError.value(
        unit,
        'unit',
        'Unsupported temperature unit',
      ),
    };
  }

  String _absoluteZeroMessage(MeasurementUnit unit) {
    return switch (unit.id) {
      'celsius' =>
        'Nhiệt độ không thể thấp hơn -273.15 °C (độ không tuyệt đối)',
      'fahrenheit' =>
        'Nhiệt độ không thể thấp hơn -459.67 °F (độ không tuyệt đối)',
      'kelvin' => 'Nhiệt độ Kelvin không thể nhỏ hơn 0 K',
      _ => 'Nhiệt độ thấp hơn độ không tuyệt đối',
    };
  }
}

final class NumberFormatter {
  const NumberFormatter._();

  static const int defaultMaxDecimals = 4;
  static const int _maxFixedDigits = 20;
  static const double _scientificUpperThreshold = 1e21;
  static const double _scientificLowerThreshold = 1e-8;
  static const int _zeroCodeUnit = 0x30;

  static double? parse(String rawInput) {
    final String normalized = rawInput.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      return null;
    }

    final double? parsed = double.tryParse(normalized);
    if (parsed == null || !parsed.isFinite) {
      return null;
    }

    return parsed;
  }

  static String format(double value, {int maxDecimals = defaultMaxDecimals}) {
    if (!value.isFinite) {
      return '';
    }
    if (value == 0) {
      return '0';
    }

    final int effectiveDecimals = _clampFractionDigits(maxDecimals);
    final double absValue = value.abs();

    if (absValue >= _scientificUpperThreshold ||
        absValue < _scientificLowerThreshold) {
      return _formatScientific(value, effectiveDecimals);
    }

    final int fractionDigits = _resolveFractionDigits(
      absValue,
      effectiveDecimals,
    );
    final String fixed = value.toStringAsFixed(fractionDigits);
    if (_indexOfExponent(fixed) >= 0) {
      return _cleanScientificString(fixed);
    }

    return _normalizeDecimalString(fixed);
  }

  static String formatExact(double value) {
    if (!value.isFinite) {
      return '';
    }
    if (value == 0) {
      return '0';
    }

    final double absValue = value.abs();
    final String raw = value.toString();
    if (_indexOfExponent(raw) < 0) {
      return _normalizeDecimalString(raw);
    }

    if (absValue >= _scientificLowerThreshold && absValue < 1) {
      return _expandNegativeExponent(raw);
    }

    return _cleanScientificString(raw);
  }

  static int _clampFractionDigits(int digits) {
    if (digits < 0) {
      return 0;
    }
    if (digits > _maxFixedDigits) {
      return _maxFixedDigits;
    }
    return digits;
  }

  static int _resolveFractionDigits(double absValue, int maxDecimals) {
    if (absValue >= 1 || maxDecimals == 0) {
      return maxDecimals;
    }

    final int exponent = _base10Exponent(absValue);
    final int leadingZeros = -exponent - 1;
    return _clampFractionDigits(leadingZeros + maxDecimals);
  }

  static int _base10Exponent(double positiveValue) {
    final String exponential = positiveValue.toStringAsExponential();
    final int eIndex = _indexOfExponent(exponential);
    return int.parse(exponential.substring(eIndex + 1));
  }

  static String _formatScientific(double value, int maxDecimals) {
    final String exponential = value.toStringAsExponential(maxDecimals);
    return _cleanScientificString(exponential);
  }

  static String _cleanScientificString(String value) {
    final int eIndex = _indexOfExponent(value);
    if (eIndex < 0) {
      return _normalizeDecimalString(value);
    }

    final String mantissa = _normalizeDecimalString(value.substring(0, eIndex));
    final String exponent = value.substring(eIndex);
    return '$mantissa$exponent';
  }

  static String _expandNegativeExponent(String scientific) {
    final int eIndex = _indexOfExponent(scientific);
    if (eIndex < 0) {
      return _normalizeDecimalString(scientific);
    }

    final String mantissaPart = scientific.substring(0, eIndex);
    final int exponent = int.parse(scientific.substring(eIndex + 1));
    if (exponent >= 0) {
      return _cleanScientificString(scientific);
    }

    final bool isNegative = mantissaPart.startsWith('-');
    final String unsignedMantissa = isNegative
        ? mantissaPart.substring(1)
        : mantissaPart;
    final int dotIndex = unsignedMantissa.indexOf('.');
    final int integerDigitsCount = dotIndex < 0
        ? unsignedMantissa.length
        : dotIndex;
    final int leadingZeros = -exponent - integerDigitsCount;
    if (leadingZeros < 0) {
      return _cleanScientificString(scientific);
    }

    final String digits = unsignedMantissa.replaceAll('.', '');
    final String sign = isNegative ? '-' : '';
    return _normalizeDecimalString('${sign}0.${'0' * leadingZeros}$digits');
  }

  static String _normalizeDecimalString(String decimal) {
    final int dotIndex = decimal.indexOf('.');
    if (dotIndex >= 0) {
      int end = decimal.length;
      while (end > dotIndex + 1 &&
          decimal.codeUnitAt(end - 1) == _zeroCodeUnit) {
        end--;
      }
      if (end == dotIndex + 1) {
        end = dotIndex;
      }
      if (end < decimal.length) {
        decimal = decimal.substring(0, end);
      }
    }
    return decimal == '-0' ? '0' : decimal;
  }

  static int _indexOfExponent(String value) {
    final int lowerIndex = value.indexOf('e');
    return lowerIndex >= 0 ? lowerIndex : value.indexOf('E');
  }
}

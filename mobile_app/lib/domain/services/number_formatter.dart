final class NumberFormatter {
  const NumberFormatter._();

  static const int defaultMaxDecimals = 4;
  static const double _zeroThreshold = 1e-10;
  static final RegExp _trailingZerosPattern = RegExp(r'0+$');
  static final RegExp _trailingDotPattern = RegExp(r'\.$');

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

    final double sanitized = value.abs() < _zeroThreshold ? 0.0 : value;
    final String fixed = sanitized.toStringAsFixed(maxDecimals);
    if (!fixed.contains('.')) {
      return fixed;
    }

    final String withoutTrailingZeros = fixed.replaceAll(
      _trailingZerosPattern,
      '',
    );
    final String cleaned = withoutTrailingZeros.replaceAll(
      _trailingDotPattern,
      '',
    );
    return cleaned == '-0' ? '0' : cleaned;
  }
}

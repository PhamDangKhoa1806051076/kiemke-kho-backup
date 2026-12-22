import 'package:material_ui/material_ui.dart';

/// Color tokens and theme helpers matching Figma UI Kit (QL17-M).
final class Ql17mColors {
  const Ql17mColors._();

  static const Color primary = Color(0xFF0F766E);
  static const Color primaryDark = Color(0xFF115E59);
  static const Color primaryLight = Color(0xFFCCFBF1);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);

  static const Color border = Color(0xFFE2E8F0);
  static const Color background = Color(0xFFF1F5F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cameraBg = Color(0xFF0B1220);

  static const Color matchGreen = Color(0xFF16A34A);
  static const Color matchGreenBg = Color(0xFFDCFCE7);

  static const Color surplusBlue = Color(0xFF2563EB);
  static const Color surplusBlueBg = Color(0xFFDBEAFE);

  static const Color deficitRed = Color(0xFFDC2626);
  static const Color deficitRedBg = Color(0xFFFEE2E2);

  static const Color warningAmber = Color(0xFFD97706);
  static const Color warningAmberBg = Color(0xFFFEF3C7);

  static const Color aiPurple = Color(0xFF7C3AED);
  static const Color aiPurpleBg = Color(0xFFEDE9FE);
}

ThemeData buildQl17mTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: Ql17mColors.primary,
    primary: Ql17mColors.primary,
    surface: Ql17mColors.surface,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Ql17mColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: Ql17mColors.surface,
      foregroundColor: Ql17mColors.textPrimary,
      elevation: 0,
      centerTitle: false,
    ),
  );
}

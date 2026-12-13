import 'package:material_ui/material_ui.dart';

final class AppTheme {
  const AppTheme._();

  static const Color primaryBlue = Color(0xFF1565C0);
  static const Color accentOrange = Color(0xFFEF6C00);
  // Dark neutral ink on accentOrange (#EF6C00) achieves 5.56:1 WCAG AA contrast.
  static const Color onAccentOrange = Color(0xFF1C1B1F);
  static const double cardRadius = 20.0;
  static const double fieldRadius = 14.0;
  static const double chipRadius = 12.0;

  static final ThemeData _lightTheme = _buildTheme(
    ColorScheme.fromSeed(
      seedColor: primaryBlue,
      secondary: accentOrange,
      onSecondary: onAccentOrange,
      brightness: Brightness.light,
    ),
  );

  static final ThemeData _darkTheme = _buildTheme(
    ColorScheme.fromSeed(
      seedColor: primaryBlue,
      secondary: accentOrange,
      onSecondary: onAccentOrange,
      brightness: Brightness.dark,
    ),
  );

  static ThemeData light() => _lightTheme;

  static ThemeData dark() => _darkTheme;

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    final bool isDark = colorScheme.brightness == Brightness.dark;
    final Color cardSurface = isDark
        ? colorScheme.surfaceContainerLow
        : colorScheme.surfaceContainerLowest;
    final Color inputFill = colorScheme.surfaceContainerHigh;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      cardTheme: _buildCardTheme(colorScheme, cardSurface),
      inputDecorationTheme: _buildInputDecorationTheme(colorScheme, inputFill),
      chipTheme: _buildChipTheme(colorScheme, cardSurface),
    );
  }

  static CardThemeData _buildCardTheme(
    ColorScheme colorScheme,
    Color cardSurface,
  ) {
    return CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cardRadius),
        side: BorderSide(color: colorScheme.outline),
      ),
      color: cardSurface,
    );
  }

  static InputDecorationTheme _buildInputDecorationTheme(
    ColorScheme colorScheme,
    Color fillColor,
  ) {
    final BorderRadius borderRadius = BorderRadius.circular(fieldRadius);
    return InputDecorationTheme(
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: colorScheme.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: colorScheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: colorScheme.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: colorScheme.error, width: 2),
      ),
    );
  }

  static ChipThemeData _buildChipTheme(
    ColorScheme colorScheme,
    Color chipBackground,
  ) {
    return ChipThemeData(
      backgroundColor: chipBackground,
      side: BorderSide(color: colorScheme.outline),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(chipRadius),
      ),
      labelStyle: TextStyle(color: colorScheme.onSurface),
    );
  }
}

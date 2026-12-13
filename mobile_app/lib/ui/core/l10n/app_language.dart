import 'dart:ui';

enum AppLanguage {
  vietnamese(languageCode: 'vi', nativeName: 'Tiếng Việt'),
  english(languageCode: 'en', nativeName: 'English');

  const AppLanguage({required this.languageCode, required this.nativeName});

  final String languageCode;
  final String nativeName;

  Locale get locale => Locale(languageCode);

  static final List<Locale> supportedLocales = List<Locale>.unmodifiable(
    values.map((AppLanguage language) => language.locale),
  );

  static AppLanguage fromLanguageCode(
    String? code, {
    AppLanguage fallback = AppLanguage.vietnamese,
  }) {
    if (code == null || code.trim().isEmpty) {
      return fallback;
    }
    final String normalized = code.trim().toLowerCase();
    for (final AppLanguage language in values) {
      if (language.languageCode == normalized) {
        return language;
      }
    }
    return fallback;
  }
}

import 'package:flutter/widgets.dart';
import 'package:stocktaking_app/data/repositories/preferences_repository.dart';
import 'package:stocktaking_app/ui/core/l10n/app_language.dart';

final class LocaleViewModel extends ChangeNotifier {
  LocaleViewModel({
    required this._repository,
    AppLanguage initialLanguage = AppLanguage.vietnamese,
  }) : _language = initialLanguage;

  final LocalePreferenceRepository _repository;
  AppLanguage _language;
  bool _disposed = false;

  AppLanguage get language => _language;

  Locale get locale => _language.locale;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> initialize() async {
    try {
      final String? savedCode = await _repository.loadLanguageCode();
      if (_disposed || savedCode == null) {
        return;
      }
      final AppLanguage resolved = AppLanguage.fromLanguageCode(
        savedCode,
        fallback: _language,
      );
      if (resolved == _language) {
        return;
      }
      _language = resolved;
      notifyListeners();
    } catch (error, stackTrace) {
      debugPrint('LocaleViewModel.initialize failed: $error\n$stackTrace');
    }
  }

  Future<void> selectLanguage(AppLanguage nextLanguage) async {
    if (_disposed || nextLanguage == _language) {
      return;
    }
    _language = nextLanguage;
    notifyListeners();
    try {
      await _repository.saveLanguageCode(nextLanguage.languageCode);
    } catch (error, stackTrace) {
      debugPrint('LocaleViewModel.selectLanguage failed: $error\n$stackTrace');
    }
  }
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocktaking_app/data/repositories/preferences_repository.dart';
import 'package:stocktaking_app/ui/core/l10n/app_language.dart';
import 'package:stocktaking_app/ui/core/l10n/locale_view_model.dart';

final class _CompleterLocaleRepository implements LocalePreferenceRepository {
  final Completer<String?> loadCompleter = Completer<String?>();

  @override
  Future<String?> loadLanguageCode() => loadCompleter.future;

  @override
  Future<void> saveLanguageCode(String languageCode) async {}
}

final class _ThrowingLocaleRepository implements LocalePreferenceRepository {
  @override
  Future<String?> loadLanguageCode() async {
    throw StateError('Simulated read failure');
  }

  @override
  Future<void> saveLanguageCode(String languageCode) async {
    throw StateError('Simulated write failure');
  }
}

void main() {
  group('AppLanguage', () {
    test('resolves supported language codes and falls back safely', () {
      expect(AppLanguage.fromLanguageCode('vi'), AppLanguage.vietnamese);
      expect(AppLanguage.fromLanguageCode('en'), AppLanguage.english);
      expect(AppLanguage.fromLanguageCode('  EN  '), AppLanguage.english);
      expect(AppLanguage.fromLanguageCode(null), AppLanguage.vietnamese);
      expect(AppLanguage.fromLanguageCode(''), AppLanguage.vietnamese);
      expect(
        AppLanguage.fromLanguageCode('fr', fallback: AppLanguage.english),
        AppLanguage.english,
      );
      expect(AppLanguage.supportedLocales, const <Locale>[
        Locale('vi'),
        Locale('en'),
      ]);
    });
  });

  group('LocaleViewModel', () {
    test('loads persisted language and switches with persistence', () async {
      final InMemoryPreferencesRepository repo =
          InMemoryPreferencesRepository();
      await repo.saveLanguageCode('en');

      final LocaleViewModel viewModel = LocaleViewModel(repository: repo);
      int notifications = 0;
      viewModel.addListener(() => notifications++);

      expect(viewModel.language, AppLanguage.vietnamese);
      expect(viewModel.locale, const Locale('vi'));

      await viewModel.initialize();
      expect(viewModel.language, AppLanguage.english);
      expect(viewModel.locale, const Locale('en'));
      expect(notifications, 1);

      // Selecting the active language is a no-op.
      await viewModel.selectLanguage(AppLanguage.english);
      expect(notifications, 1);

      // Switching back to Vietnamese updates state and persists code.
      await viewModel.selectLanguage(AppLanguage.vietnamese);
      expect(viewModel.language, AppLanguage.vietnamese);
      expect(viewModel.locale, const Locale('vi'));
      expect(await repo.loadLanguageCode(), 'vi');
      expect(notifications, 2);
    });

    test('handles repository failures without throwing', () async {
      final LocaleViewModel viewModel = LocaleViewModel(
        repository: _ThrowingLocaleRepository(),
      );

      await expectLater(viewModel.initialize(), completes);
      expect(viewModel.language, AppLanguage.vietnamese);

      await expectLater(
        viewModel.selectLanguage(AppLanguage.english),
        completes,
      );
      expect(viewModel.language, AppLanguage.english);
    });

    test('skips notifications if disposed while initialize is pending', () async {
      final _CompleterLocaleRepository repo = _CompleterLocaleRepository();
      final LocaleViewModel viewModel = LocaleViewModel(repository: repo);

      final Future<void> pendingInit = viewModel.initialize();
      viewModel.dispose();
      repo.loadCompleter.complete('en');

      await expectLater(pendingInit, completes);
      expect(viewModel.language, AppLanguage.vietnamese);
    });
  });
}

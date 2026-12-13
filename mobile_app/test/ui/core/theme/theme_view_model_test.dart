import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/data/repositories/preferences_repository.dart';
import 'package:stocktaking_app/ui/core/theme/theme_view_model.dart';

final class _ThrowingThemeRepository implements ThemePreferenceRepository {
  @override
  Future<bool?> loadIsDarkMode() async {
    throw StateError('Simulated theme read failure');
  }

  @override
  Future<void> saveIsDarkMode(bool isDarkMode) async {
    throw StateError('Simulated theme write failure');
  }
}

void main() {
  group('ThemeViewModel', () {
    test('loads persisted theme mode and toggles with persistence', () async {
      final InMemoryPreferencesRepository repo =
          InMemoryPreferencesRepository();
      await repo.saveIsDarkMode(true);

      final ThemeViewModel viewModel = ThemeViewModel(repository: repo);
      int notifications = 0;
      viewModel.addListener(() => notifications++);

      expect(viewModel.themeMode, ThemeMode.system);

      await viewModel.initialize();
      expect(viewModel.themeMode, ThemeMode.dark);
      expect(notifications, 1);

      // Re-initializing with the same persisted mode does not emit extra noise.
      await viewModel.initialize();
      expect(notifications, 1);

      await viewModel.toggleTheme(Brightness.dark);
      expect(viewModel.themeMode, ThemeMode.light);
      expect(await repo.loadIsDarkMode(), isFalse);
      expect(notifications, 2);

      await viewModel.toggleTheme(Brightness.light);
      expect(viewModel.themeMode, ThemeMode.dark);
      expect(await repo.loadIsDarkMode(), isTrue);
      expect(notifications, 3);
    });

    test('handles repository failures without throwing', () async {
      final ThemeViewModel viewModel = ThemeViewModel(
        repository: _ThrowingThemeRepository(),
      );

      await expectLater(viewModel.initialize(), completes);
      expect(viewModel.themeMode, ThemeMode.system);

      await expectLater(viewModel.toggleTheme(Brightness.light), completes);
      expect(viewModel.themeMode, ThemeMode.dark);
    });
  });
}

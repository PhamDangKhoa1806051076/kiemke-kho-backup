import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/data/repositories/preferences_repository.dart';

final class ThemeViewModel extends ChangeNotifier {
  ThemeViewModel({required this._repository});

  final ThemePreferenceRepository _repository;

  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  Future<void> initialize() async {
    final bool? savedDarkMode = await _repository.loadIsDarkMode();
    if (savedDarkMode == null) {
      return;
    }
    _themeMode = savedDarkMode ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  Future<void> toggleTheme(Brightness currentBrightness) async {
    final bool nextIsDark = currentBrightness != Brightness.dark;
    _themeMode = nextIsDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    await _repository.saveIsDarkMode(nextIsDark);
  }
}

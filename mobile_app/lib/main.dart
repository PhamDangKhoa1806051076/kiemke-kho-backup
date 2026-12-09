import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stocktaking_app/app.dart';
import 'package:stocktaking_app/data/repositories/preferences_repository.dart';
import 'package:stocktaking_app/domain/converters/converter_registry.dart';
import 'package:stocktaking_app/ui/core/theme/theme_view_model.dart';
import 'package:stocktaking_app/ui/features/converter/view_models/converter_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final ConverterRegistry registry = ConverterRegistry.standard();
  final ({ConversionHistoryRepository history, ThemePreferenceRepository theme})
  repositories = await _createRepositories(registry);

  final ThemeViewModel themeViewModel = ThemeViewModel(
    repository: repositories.theme,
  );
  final ConverterViewModel converterViewModel = ConverterViewModel(
    registry: registry,
    historyRepository: repositories.history,
  );

  await Future.wait<void>(<Future<void>>[
    _runSafely('themeViewModel.initialize', themeViewModel.initialize),
    _runSafely('converterViewModel.initialize', converterViewModel.initialize),
  ]);

  runApp(
    QuickUnitConverterApp(
      converterViewModel: converterViewModel,
      themeViewModel: themeViewModel,
    ),
  );
}

Future<({ConversionHistoryRepository history, ThemePreferenceRepository theme})>
_createRepositories(ConverterRegistry registry) async {
  try {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final SharedPreferencesRepository repository = SharedPreferencesRepository(
      preferences: preferences,
      registry: registry,
    );
    return (history: repository, theme: repository);
  } catch (error, stackTrace) {
    debugPrint('Failed to initialize SharedPreferences: $error\n$stackTrace');
    final InMemoryPreferencesRepository fallback =
        InMemoryPreferencesRepository();
    return (history: fallback, theme: fallback);
  }
}

Future<void> _runSafely(
  String operationName,
  Future<void> Function() action,
) async {
  try {
    await action();
  } catch (error, stackTrace) {
    debugPrint('Failed during $operationName: $error\n$stackTrace');
  }
}

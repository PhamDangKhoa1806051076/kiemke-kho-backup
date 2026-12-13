import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stocktaking_app/app.dart';
import 'package:stocktaking_app/data/repositories/preferences_repository.dart';
import 'package:stocktaking_app/domain/converters/converter_registry.dart';
import 'package:stocktaking_app/ui/core/l10n/locale_view_model.dart';
import 'package:stocktaking_app/ui/core/theme/theme_view_model.dart';
import 'package:stocktaking_app/ui/features/converter/view_models/converter_view_model.dart';

typedef _AppRepositories = ({
  ConversionHistoryRepository history,
  ConverterSelectionRepository selection,
  ThemePreferenceRepository theme,
  LocalePreferenceRepository locale,
});

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final ConverterRegistry registry = ConverterRegistry.standard();
  final _AppRepositories repositories = await _createRepositories(registry);

  final ThemeViewModel themeViewModel = ThemeViewModel(
    repository: repositories.theme,
  );
  final LocaleViewModel localeViewModel = LocaleViewModel(
    repository: repositories.locale,
  );
  final ConverterViewModel converterViewModel = ConverterViewModel(
    registry: registry,
    historyRepository: repositories.history,
    selectionRepository: repositories.selection,
  );

  await Future.wait<void>(<Future<void>>[
    _runSafely('themeViewModel.initialize', themeViewModel.initialize),
    _runSafely('localeViewModel.initialize', localeViewModel.initialize),
    _runSafely('converterViewModel.initialize', converterViewModel.initialize),
  ]);

  runApp(
    QuickUnitConverterApp(
      converterViewModel: converterViewModel,
      themeViewModel: themeViewModel,
      localeViewModel: localeViewModel,
    ),
  );
}

Future<_AppRepositories> _createRepositories(ConverterRegistry registry) async {
  try {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final SharedPreferencesRepository repository = SharedPreferencesRepository(
      preferences: preferences,
      registry: registry,
    );
    return (
      history: repository,
      selection: repository,
      theme: repository,
      locale: repository,
    );
  } catch (error, stackTrace) {
    debugPrint('Failed to initialize SharedPreferences: $error\n$stackTrace');
    final InMemoryPreferencesRepository fallback =
        InMemoryPreferencesRepository();
    return (
      history: fallback,
      selection: fallback,
      theme: fallback,
      locale: fallback,
    );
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

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stocktaking_app/app.dart';
import 'package:stocktaking_app/data/repositories/preferences_repository.dart';
import 'package:stocktaking_app/domain/converters/converter_registry.dart';
import 'package:stocktaking_app/ui/core/theme/theme_view_model.dart';
import 'package:stocktaking_app/ui/features/converter/view_models/converter_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final SharedPreferences preferences = await SharedPreferences.getInstance();
  final ConverterRegistry registry = ConverterRegistry.standard();
  final SharedPreferencesRepository repository = SharedPreferencesRepository(
    preferences: preferences,
    registry: registry,
  );

  final ThemeViewModel themeViewModel = ThemeViewModel(repository: repository);
  final ConverterViewModel converterViewModel = ConverterViewModel(
    registry: registry,
    historyRepository: repository,
  );

  await Future.wait<void>(<Future<void>>[
    themeViewModel.initialize(),
    converterViewModel.initialize(),
  ]);

  runApp(
    QuickUnitConverterApp(
      converterViewModel: converterViewModel,
      themeViewModel: themeViewModel,
    ),
  );
}

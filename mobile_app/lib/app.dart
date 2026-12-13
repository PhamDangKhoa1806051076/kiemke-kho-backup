import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/l10n/generated/app_localizations.dart';
import 'package:stocktaking_app/ui/core/l10n/app_language.dart';
import 'package:stocktaking_app/ui/core/l10n/locale_view_model.dart';
import 'package:stocktaking_app/ui/core/theme/app_theme.dart';
import 'package:stocktaking_app/ui/core/theme/theme_view_model.dart';
import 'package:stocktaking_app/ui/features/converter/view_models/converter_view_model.dart';
import 'package:stocktaking_app/ui/features/converter/views/converter_screen.dart';

class QuickUnitConverterApp extends StatelessWidget {
  const QuickUnitConverterApp({
    super.key,
    required this.converterViewModel,
    required this.themeViewModel,
    required this.localeViewModel,
  });

  final ConverterViewModel converterViewModel;
  final ThemeViewModel themeViewModel;
  final LocaleViewModel localeViewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        themeViewModel,
        localeViewModel,
      ]),
      child: ConverterScreen(
        viewModel: converterViewModel,
        themeViewModel: themeViewModel,
        localeViewModel: localeViewModel,
      ),
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          onGenerateTitle: (BuildContext context) =>
              AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          locale: localeViewModel.locale,
          supportedLocales: AppLanguage.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeViewModel.themeMode,
          home: child,
        );
      },
    );
  }
}

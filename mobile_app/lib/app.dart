import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/ui/core/theme/app_theme.dart';
import 'package:stocktaking_app/ui/core/theme/theme_view_model.dart';
import 'package:stocktaking_app/ui/features/converter/view_models/converter_view_model.dart';
import 'package:stocktaking_app/ui/features/converter/views/converter_screen.dart';

class QuickUnitConverterApp extends StatelessWidget {
  const QuickUnitConverterApp({
    super.key,
    required this.converterViewModel,
    required this.themeViewModel,
  });

  final ConverterViewModel converterViewModel;
  final ThemeViewModel themeViewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeViewModel,
      builder: (BuildContext context, _) {
        return MaterialApp(
          title: 'Đổi Đơn Vị Nhanh',
          debugShowCheckedModeBanner: false,
          locale: const Locale('vi'),
          supportedLocales: const <Locale>[Locale('vi')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeViewModel.themeMode,
          home: ConverterScreen(
            viewModel: converterViewModel,
            themeViewModel: themeViewModel,
          ),
        );
      },
    );
  }
}

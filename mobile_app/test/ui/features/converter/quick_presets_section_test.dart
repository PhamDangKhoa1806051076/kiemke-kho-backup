import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/domain/converters/temperature_converter.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/l10n/generated/app_localizations.dart';
import 'package:stocktaking_app/ui/core/l10n/app_language.dart';
import 'package:stocktaking_app/ui/features/converter/widgets/quick_presets_section.dart';

void main() {
  Widget wrapWithLocalization({
    required Locale locale,
    required Widget child,
  }) {
    return MaterialApp(
      locale: locale,
      supportedLocales: AppLanguage.supportedLocales,
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Scaffold(body: child),
    );
  }

  group('QuickPresetsSection', () {
    testWidgets('renders nothing when preset list is empty', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWithLocalization(
          locale: AppLanguage.vietnamese.locale,
          child: QuickPresetsSection(
            presets: const <QuickPreset>[],
            onPresetSelected: (_) {},
          ),
        ),
      );

      expect(find.byType(ActionChip), findsNothing);
      expect(find.text('Mốc tham khảo nhanh'), findsNothing);
    });

    testWidgets('renders localized presets and reports tapped preset', (
      WidgetTester tester,
    ) async {
      QuickPreset? selectedPreset;
      final List<QuickPreset> presets = const TemperatureConverter().presets;

      await tester.pumpWidget(
        wrapWithLocalization(
          locale: AppLanguage.english.locale,
          child: QuickPresetsSection(
            presets: presets,
            onPresetSelected: (QuickPreset preset) => selectedPreset = preset,
          ),
        ),
      );

      expect(find.text('Quick presets'), findsOneWidget);
      expect(find.text('Body temp (37 °C)'), findsOneWidget);

      await tester.tap(find.text('Body temp (37 °C)'));
      await tester.pump();

      expect(selectedPreset, isNotNull);
      expect(selectedPreset!.value, 37);
      expect(selectedPreset!.unit, TemperatureUnits.celsius);
    });
  });
}

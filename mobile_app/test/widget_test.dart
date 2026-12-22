import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/app.dart';
import 'package:stocktaking_app/data/repositories/preferences_repository.dart';
import 'package:stocktaking_app/domain/converters/converter_registry.dart';
import 'package:stocktaking_app/domain/converters/length_units.dart';
import 'package:stocktaking_app/domain/converters/mass_units.dart';
import 'package:stocktaking_app/domain/converters/temperature_converter.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/converter_selection.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';
import 'package:stocktaking_app/ui/core/l10n/app_language.dart';
import 'package:stocktaking_app/ui/core/l10n/locale_view_model.dart';
import 'package:stocktaking_app/ui/core/theme/app_theme.dart';
import 'package:stocktaking_app/ui/core/theme/theme_view_model.dart';
import 'package:stocktaking_app/ui/features/converter/view_models/converter_view_model.dart';
import 'package:stocktaking_app/ui/features/converter/widgets/category_selector.dart';
import 'package:stocktaking_app/ui/features/converter/widgets/conversion_card.dart';
import 'package:stocktaking_app/ui/features/converter/widgets/history_section.dart';
import 'package:stocktaking_app/ui/features/converter/widgets/quick_presets_section.dart';

final class _FakePreferencesRepository
    implements
        ConversionHistoryRepository,
        ConverterSelectionRepository,
        ThemePreferenceRepository,
        LocalePreferenceRepository {
  List<ConversionHistoryEntry> _history = const <ConversionHistoryEntry>[];
  ConverterSelection? _selection;
  bool? _isDarkMode;
  String? _languageCode;

  @override
  Future<List<ConversionHistoryEntry>> loadHistory() async => _history;

  @override
  Future<void> saveHistory(List<ConversionHistoryEntry> entries) async {
    _history = List<ConversionHistoryEntry>.of(entries);
  }

  @override
  Future<ConverterSelection?> loadSelection() async => _selection;

  @override
  Future<void> saveSelection(ConverterSelection selection) async {
    _selection = selection;
  }

  @override
  Future<bool?> loadIsDarkMode() async => _isDarkMode;

  @override
  Future<void> saveIsDarkMode(bool isDarkMode) async {
    _isDarkMode = isDarkMode;
  }

  @override
  Future<String?> loadLanguageCode() async => _languageCode;

  @override
  Future<void> saveLanguageCode(String languageCode) async {
    _languageCode = languageCode;
  }
}

double _relativeLuminance(Color color) {
  double linearize(double channel) {
    return channel <= 0.03928
        ? channel / 12.92
        : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * linearize(color.r) +
      0.7152 * linearize(color.g) +
      0.0722 * linearize(color.b);
}

double _wcagContrastRatio(Color first, Color second) {
  final double l1 = _relativeLuminance(first);
  final double l2 = _relativeLuminance(second);
  final double lighter = math.max(l1, l2);
  final double darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  late _FakePreferencesRepository fakeRepo;
  late ConverterViewModel converterViewModel;
  late ThemeViewModel themeViewModel;
  late LocaleViewModel localeViewModel;

  setUp(() {
    fakeRepo = _FakePreferencesRepository();
    converterViewModel = ConverterViewModel(
      registry: ConverterRegistry.standard(),
      historyRepository: fakeRepo,
      selectionRepository: fakeRepo,
      clock: () => DateTime(2026, 12, 8, 16, 15),
    );
    themeViewModel = ThemeViewModel(repository: fakeRepo);
    localeViewModel = LocaleViewModel(repository: fakeRepo);
  });

  Widget buildApp() {
    return QuickUnitConverterApp(
      converterViewModel: converterViewModel,
      themeViewModel: themeViewModel,
      localeViewModel: localeViewModel,
    );
  }

  void setViewportSize(
    WidgetTester tester,
    Size logicalSize, {
    double textScale = 1.0,
  }) {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = logicalSize;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });
  }

  testWidgets('converts temperature live and swaps direction', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());

    expect(find.text('Đổi Đơn Vị Nhanh'), findsOneWidget);
    expect(find.text('Nhiệt độ'), findsOneWidget);
    expect(find.text('Khối lượng'), findsOneWidget);
    expect(find.text('Độ dài'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('converter_input_field')),
      '33',
    );
    await tester.pump();

    expect(find.text('91.4 °F'), findsOneWidget);

    await tester.tap(find.byKey(const Key('swap_units_button')));
    await tester.pump();

    expect(find.text('0.5556 °C'), findsOneWidget);
  });

  testWidgets('switches category to mass and applies quick preset', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());

    await tester.tap(find.text('Khối lượng'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('1 kg'));
    await tester.pump();

    expect(find.text('1000 g'), findsOneWidget);
  });

  testWidgets('shows validation error with icon and hides save/copy actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());

    await tester.enterText(
      find.byKey(const Key('converter_input_field')),
      '-300',
    );
    await tester.pump();

    expect(find.byKey(const Key('conversion_error_text')), findsOneWidget);
    expect(find.textContaining('-273.15'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsAtLeastNWidgets(1));
    expect(find.byKey(const Key('copy_result_button')), findsNothing);
    expect(find.byKey(const Key('save_history_button')), findsNothing);

    final TextField textField = tester.widget<TextField>(
      find.byKey(const Key('converter_input_field')),
    );
    expect(textField.decoration?.error, isNotNull);
  });

  testWidgets('saves conversion to history with date/time and clears history', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());

    await tester.enterText(
      find.byKey(const Key('converter_input_field')),
      '100',
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('save_history_button')));
    await tester.pumpAndSettle();

    expect(find.text('100 °C = 212 °F'), findsOneWidget);
    expect(find.text('Nhiệt độ • 08/12 16:15'), findsOneWidget);

    final Finder clearHistoryButton = find.byKey(
      const Key('clear_history_button'),
    );
    await tester.ensureVisible(clearHistoryButton);
    await tester.pumpAndSettle();
    await tester.tap(clearHistoryButton);
    await tester.pumpAndSettle();

    expect(find.text('100 °C = 212 °F'), findsNothing);
  });

  testWidgets('toggles light and dark theme cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());

    expect(themeViewModel.themeMode, ThemeMode.system);

    await tester.tap(find.byKey(const Key('toggle_theme_button')));
    await tester.pumpAndSettle();

    expect(themeViewModel.themeMode, ThemeMode.dark);
  });

  testWidgets('copies result to clipboard and shows 3s snackbar feedback', (
    WidgetTester tester,
  ) async {
    String? copiedText;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (
          MethodCall call,
        ) async {
          if (call.method == 'Clipboard.setData') {
            final Map<Object?, Object?> args =
                call.arguments as Map<Object?, Object?>;
            copiedText = args['text'] as String?;
          }
          return null;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await tester.pumpWidget(buildApp());
    await tester.enterText(
      find.byKey(const Key('converter_input_field')),
      '100',
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('copy_result_button')));
    await tester.pump();

    expect(copiedText, '212 °F');
    expect(find.text('Đã sao chép: 212 °F'), findsOneWidget);
    final SnackBar snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snackBar.duration.inSeconds, greaterThanOrEqualTo(3));
  });

  testWidgets('clear button clears input while preserving text field focus', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());

    final Finder inputFinder = find.byKey(const Key('converter_input_field'));
    await tester.tap(inputFinder);
    await tester.pump();
    await tester.enterText(inputFinder, '37');
    await tester.pump();

    expect(find.byKey(const Key('clear_input_button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('clear_input_button')));
    await tester.pump();

    final TextField textField = tester.widget<TextField>(inputFinder);
    expect(textField.controller?.text, isEmpty);
    expect(textField.focusNode?.hasFocus, isTrue);
    expect(find.byKey(const Key('conversion_result_text')), findsNothing);
  });

  testWidgets('keyboard Done action saves current conversion to history', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());

    final Finder inputFinder = find.byKey(const Key('converter_input_field'));
    await tester.tap(inputFinder);
    await tester.enterText(inputFinder, '25');
    await tester.pump();

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('25 °C = 77 °F'), findsOneWidget);
    expect(find.text('Đã lưu vào lịch sử'), findsOneWidget);
  });

  testWidgets('selects units via DropdownButtonFormField cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());

    expect(
      find.byType(DropdownButtonFormField<MeasurementUnit>),
      findsNWidgets(2),
    );

    await tester.tap(find.byKey(const Key('to_unit_dropdown')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kelvin (K)').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('converter_input_field')), '0');
    await tester.pump();

    expect(find.text('273.15 K'), findsOneWidget);
  });

  testWidgets(
    'deletes individual history item with distinct tooltip description',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildApp());

      final Finder inputFinder = find.byKey(const Key('converter_input_field'));
      await tester.enterText(inputFinder, '0');
      await tester.pump();
      await tester.tap(find.byKey(const Key('save_history_button')));
      await tester.pumpAndSettle();

      await tester.enterText(inputFinder, '100');
      await tester.pump();
      await tester.tap(find.byKey(const Key('save_history_button')));
      await tester.pumpAndSettle();

      final IconButton firstDelete = tester.widget<IconButton>(
        find.byKey(const Key('delete_history_0')),
      );
      final IconButton secondDelete = tester.widget<IconButton>(
        find.byKey(const Key('delete_history_1')),
      );
      expect(firstDelete.tooltip, 'Xóa mục 100 °C = 212 °F');
      expect(secondDelete.tooltip, 'Xóa mục 0 °C = 32 °F');

      final Finder firstDeleteFinder = find.byKey(
        const Key('delete_history_0'),
      );
      await tester.ensureVisible(firstDeleteFinder);
      await tester.pumpAndSettle();
      await tester.tap(firstDeleteFinder);
      await tester.pumpAndSettle();

      expect(find.text('100 °C = 212 °F'), findsNothing);
      expect(find.text('0 °C = 32 °F'), findsOneWidget);
    },
  );

  testWidgets('restoring bottom history entry scrolls screen back to top', (
    WidgetTester tester,
  ) async {
    setViewportSize(tester, const Size(360, 640));

    final List<ConversionHistoryEntry> seededEntries =
        List<ConversionHistoryEntry>.generate(
          8,
          (int index) => ConversionHistoryEntry(
            category: UnitCategory.temperature,
            inputValue: (index + 1) * 10.0,
            fromUnit: TemperatureUnits.celsius,
            outputValue: (index + 1) * 10.0 * 1.8 + 32,
            toUnit: TemperatureUnits.fahrenheit,
            timestamp: DateTime(2026, 12, 8, 16, index),
            rawInput: '${(index + 1) * 10}',
          ),
        );
    await fakeRepo.saveHistory(seededEntries);
    await converterViewModel.initialize();

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    final Finder scrollFinder = find.byKey(const Key('converter_scroll_view'));
    final SingleChildScrollView scrollView = tester
        .widget<SingleChildScrollView>(scrollFinder);
    final ScrollController controller = scrollView.controller!;

    final Finder bottomEntry = find.text('80 °C = 176 °F');
    await tester.ensureVisible(bottomEntry);
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));

    await tester.tap(bottomEntry);
    await tester.pumpAndSettle();

    expect(controller.offset, 0.0);
    expect(converterViewModel.rawInput, '80');
    expect(find.text('176 °F'), findsOneWidget);
  });

  testWidgets('input formatter blocks invalid characters and limits length', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildApp());

    final Finder inputFinder = find.byKey(const Key('converter_input_field'));

    // Comma normalizes to dot in temperature mode.
    await tester.enterText(inputFinder, '37,5');
    await tester.pump();
    expect(tester.widget<TextField>(inputFinder).controller?.text, '37.5');

    // Leading/trailing whitespace on paste is trimmed and normalized cleanly.
    await tester.enterText(inputFinder, '  -40,5  ');
    await tester.pump();
    expect(tester.widget<TextField>(inputFinder).controller?.text, '-40.5');

    // Scientific notation, internal spaces, and letters are blocked.
    await tester.enterText(inputFinder, '1e5');
    await tester.pump();
    expect(tester.widget<TextField>(inputFinder).controller?.text, '-40.5');

    await tester.enterText(inputFinder, '12 3');
    await tester.pump();
    expect(tester.widget<TextField>(inputFinder).controller?.text, '-40.5');

    // Enforces maxLength of 20 characters.
    await tester.enterText(inputFinder, '1234567890123456789012345');
    await tester.pump();
    expect(
      tester.widget<TextField>(inputFinder).controller?.text.length,
      lessThanOrEqualTo(20),
    );

    // Switching from negative temperature to mass clears negative input cleanly.
    await tester.enterText(inputFinder, '-10');
    await tester.pump();
    await tester.tap(find.text('Khối lượng'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(inputFinder).controller?.text, isEmpty);

    // Negative sign is blocked in mass category.
    await tester.enterText(inputFinder, '-5');
    await tester.pump();
    expect(tester.widget<TextField>(inputFinder).controller?.text, isEmpty);
  });

  testWidgets(
    'displays and restores high-precision mass history entries without rounding loss',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildApp());

      await tester.tap(find.text('Khối lượng'));
      await tester.pumpAndSettle();

      final Finder inputFinder = find.byKey(const Key('converter_input_field'));
      final Finder saveButtonFinder = find.byKey(
        const Key('save_history_button'),
      );

      // Save 1.23456 kg -> 1234.56 g and verify exact display & tooltip.
      await tester.enterText(inputFinder, '1.23456');
      await tester.pump();
      expect(find.text('1234.56 g'), findsOneWidget);

      await tester.tap(saveButtonFinder);
      await tester.pumpAndSettle();

      expect(find.text('1.23456 kg = 1234.56 g'), findsOneWidget);
      final IconButton firstDelete = tester.widget<IconButton>(
        find.byKey(const Key('delete_history_0')),
      );
      expect(firstDelete.tooltip, 'Xóa mục 1.23456 kg = 1234.56 g');

      // Save 0.00001 kg -> 0.01 g and verify exact display & tooltip.
      await tester.enterText(inputFinder, '0.00001');
      await tester.pump();
      expect(find.text('0.01 g'), findsOneWidget);

      await tester.tap(saveButtonFinder);
      await tester.pumpAndSettle();

      expect(find.text('0.00001 kg = 0.01 g'), findsOneWidget);
      final IconButton latestDelete = tester.widget<IconButton>(
        find.byKey(const Key('delete_history_0')),
      );
      expect(latestDelete.tooltip, 'Xóa mục 0.00001 kg = 0.01 g');

      // Restore 1.23456 kg entry and verify exact input and output.
      final Finder entryOne = find.text('1.23456 kg = 1234.56 g');
      await tester.ensureVisible(entryOne);
      await tester.pumpAndSettle();
      await tester.tap(entryOne);
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(inputFinder).controller?.text, '1.23456');
      expect(find.text('1234.56 g'), findsOneWidget);

      // Restore 0.00001 kg entry and verify exact input and output.
      final Finder entryTwo = find.text('0.00001 kg = 0.01 g');
      await tester.ensureVisible(entryTwo);
      await tester.pumpAndSettle();
      await tester.tap(entryTwo);
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(inputFinder).controller?.text, '0.00001');
      expect(find.text('0.01 g'), findsOneWidget);
    },
  );

  testWidgets(
    'renders without overflow on narrow viewports and 1.5x text scale',
    (WidgetTester tester) async {
      final List<(Size, double)> viewports = <(Size, double)>[
        (const Size(320, 640), 1.0),
        (const Size(360, 740), 1.0),
        (const Size(412, 892), 1.0),
        (const Size(320, 640), 1.5),
        (const Size(360, 740), 1.5),
        (const Size(412, 892), 1.5),
      ];

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      for (final (Size size, double scale) in viewports) {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = size;
        tester.platformDispatcher.textScaleFactorTestValue = scale;

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(buildApp());
        await tester.pumpAndSettle();

        final BuildContext context = tester.element(
          find.byKey(const Key('converter_input_field')),
        );
        expect(MediaQuery.sizeOf(context), size);
        expect(
          MediaQuery.textScalerOf(context).scale(14),
          closeTo(14 * scale, 0.01),
        );

        expect(tester.takeException(), isNull);
        expect(find.text('Khối lượng'), findsOneWidget);

        await tester.tap(find.text('Khối lượng'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Kilogram (kg)'), findsOneWidget);

        await tester.tap(find.text('Độ dài'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Centimet (cm)'), findsOneWidget);

        final Finder inputFinder = find.byKey(
          const Key('converter_input_field'),
        );
        await tester.ensureVisible(inputFinder);
        await tester.pumpAndSettle();
        await tester.enterText(inputFinder, '12.5');
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'meets Android tap target, labeled tap target, semantics, and vi locale guidelines',
    (WidgetTester tester) async {
      setViewportSize(tester, const Size(412, 915));
      final SemanticsHandle semanticsHandle = tester.ensureSemantics();
      try {
        await fakeRepo.saveHistory(<ConversionHistoryEntry>[
          ConversionHistoryEntry(
            category: UnitCategory.length,
            inputValue: 1,
            fromUnit: LengthUnits.meter,
            outputValue: 100,
            toUnit: LengthUnits.centimeter,
            timestamp: DateTime(2026, 12, 8, 16, 15),
            rawInput: '1',
          ),
          ConversionHistoryEntry(
            category: UnitCategory.mass,
            inputValue: 1,
            fromUnit: MassUnits.kilogram,
            outputValue: 1000,
            toUnit: MassUnits.gram,
            timestamp: DateTime(2026, 12, 8, 16, 10),
            rawInput: '1',
          ),
        ]);
        await converterViewModel.initialize();

        await tester.pumpWidget(buildApp());
        await tester.enterText(
          find.byKey(const Key('converter_input_field')),
          '37',
        );
        await tester.pumpAndSettle();

        // Locale is Vietnamese ('vi').
        final BuildContext screenContext = tester.element(
          find.byKey(const Key('converter_input_field')),
        );
        expect(Localizations.localeOf(screenContext).languageCode, 'vi');

        // Result widget is non-editable Text (not SelectableText) with liveRegion.
        expect(find.byType(SelectableText), findsNothing);
        expect(
          tester.widget(find.byKey(const Key('conversion_result_text'))),
          isA<Text>(),
        );
        expect(
          tester
              .getSemantics(find.byKey(const Key('conversion_result_text')))
              .flagsCollection
              .isLiveRegion,
          isTrue,
        );

        // Section headers expose Semantics(header: true).
        expect(
          tester
              .getSemantics(find.text('Mốc tham khảo nhanh'))
              .flagsCollection
              .isHeader,
          isTrue,
        );
        expect(
          tester
              .getSemantics(find.text('Lịch sử gần đây'))
              .flagsCollection
              .isHeader,
          isTrue,
        );

        // Verify Android tap target and labeled tap target guidelines on Temperature.
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        // Verify error state also exposes liveRegion and meets tap target guidelines.
        await tester.enterText(
          find.byKey(const Key('converter_input_field')),
          '-300',
        );
        await tester.pumpAndSettle();
        expect(
          tester
              .getSemantics(find.byKey(const Key('conversion_error_text')))
              .flagsCollection
              .isLiveRegion,
          isTrue,
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        // Verify on Length (includes short preset chips such as '1 m').
        await tester.tap(find.text('Độ dài'));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        semanticsHandle.dispose();
      }
    },
  );

  test('AppTheme light and dark schemes satisfy WCAG contrast thresholds', () {
    expect(identical(AppTheme.light(), AppTheme.light()), isTrue);
    expect(identical(AppTheme.dark(), AppTheme.dark()), isTrue);

    for (final ThemeData theme in <ThemeData>[
      AppTheme.light(),
      AppTheme.dark(),
    ]) {
      final ColorScheme scheme = theme.colorScheme;
      final Color cardColor = theme.cardTheme.color!;
      final Color inputFillColor = theme.inputDecorationTheme.fillColor!;
      final Color inputBorderColor =
          (theme.inputDecorationTheme.enabledBorder! as OutlineInputBorder)
              .borderSide
              .color;
      final Color chipBgColor = theme.chipTheme.backgroundColor!;
      final Color chipBorderColor = theme.chipTheme.side!.color;

      // onSecondary on secondary must meet WCAG AA normal text (>= 4.5:1).
      expect(
        _wcagContrastRatio(scheme.onSecondary, scheme.secondary),
        greaterThanOrEqualTo(4.5),
      );

      // Input fill must be visually separated from card background.
      expect(inputFillColor, isNot(equals(cardColor)));

      // Input border must meet WCAG UI component contrast (>= 3.0:1) against both fill and card.
      expect(
        _wcagContrastRatio(inputBorderColor, inputFillColor),
        greaterThanOrEqualTo(3.0),
      );
      expect(
        _wcagContrastRatio(inputBorderColor, cardColor),
        greaterThanOrEqualTo(3.0),
      );

      // Chip border must meet WCAG UI component contrast (>= 3.0:1) against chip bg and surface.
      expect(
        _wcagContrastRatio(chipBorderColor, chipBgColor),
        greaterThanOrEqualTo(3.0),
      );
      expect(
        _wcagContrastRatio(chipBorderColor, scheme.surface),
        greaterThanOrEqualTo(3.0),
      );
    }
  });

  testWidgets(
    'switches seamlessly between Vietnamese and English across all sections',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildApp());

      expect(find.text('Đổi Đơn Vị Nhanh'), findsOneWidget);
      expect(localeViewModel.language, AppLanguage.vietnamese);

      // Switch to English from the AppBar language menu.
      await tester.tap(find.byKey(const Key('change_language_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('language_option_en')));
      await tester.pumpAndSettle();

      final BuildContext enContext = tester.element(
        find.byKey(const Key('converter_input_field')),
      );
      expect(Localizations.localeOf(enContext).languageCode, 'en');
      expect(localeViewModel.language, AppLanguage.english);
      expect(await fakeRepo.loadLanguageCode(), 'en');

      expect(find.text('Quick Unit Converter'), findsOneWidget);
      expect(find.text('Temperature'), findsOneWidget);
      expect(find.text('Mass'), findsOneWidget);
      expect(find.text('Length'), findsOneWidget);
      expect(find.text('Freezing (0 °C)'), findsOneWidget);
      expect(find.text('Quick presets'), findsOneWidget);
      expect(find.text('Recent history'), findsOneWidget);

      // Validation error renders in English.
      await tester.enterText(
        find.byKey(const Key('converter_input_field')),
        '-300',
      );
      await tester.pump();
      expect(
        find.text('Temperature cannot be below -273.15 °C (absolute zero)'),
        findsOneWidget,
      );

      // Switch to Mass, convert 1 g -> metric ton, and save to history.
      await tester.tap(find.text('Mass'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('from_unit_dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gram (g)').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('to_unit_dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Metric ton (t)').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('converter_input_field')),
        '1',
      );
      await tester.pump();
      expect(find.text('0.000001 t'), findsOneWidget);
      expect(find.text('Formula: 1 t = 1000000 g'), findsOneWidget);

      await tester.tap(find.byKey(const Key('save_history_button')));
      await tester.pumpAndSettle();
      expect(find.text('Saved to history'), findsOneWidget);
      expect(find.text('1 g = 0.000001 t'), findsOneWidget);
      expect(find.text('Mass • 08/12 16:15'), findsOneWidget);

      // Switch back to Vietnamese and verify live localized re-render.
      await tester.tap(find.byKey(const Key('change_language_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('language_option_vi')));
      await tester.pumpAndSettle();

      expect(find.text('Đổi Đơn Vị Nhanh'), findsOneWidget);
      expect(find.text('0.000001 tấn'), findsOneWidget);
      expect(find.text('Công thức: 1 tấn = 1000000 g'), findsOneWidget);
      expect(find.text('1 g = 0.000001 tấn'), findsOneWidget);
      expect(find.text('Khối lượng • 08/12 16:15'), findsOneWidget);
    },
  );

  testWidgets(
    'English locale renders cleanly on 320px at 1.5x scale and meets a11y guidelines',
    (WidgetTester tester) async {
      await localeViewModel.selectLanguage(AppLanguage.english);
      setViewportSize(tester, const Size(320, 640), textScale: 1.5);

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Quick Unit Converter'), findsOneWidget);

      await tester.tap(find.text('Mass'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Length'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Verify a11y tap target & label guidelines on standard phone viewport.
      tester.view.physicalSize = const Size(412, 915);
      tester.platformDispatcher.textScaleFactorTestValue = 1.0;
      await tester.pumpAndSettle();

      final SemanticsHandle semanticsHandle = tester.ensureSemantics();
      try {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        semanticsHandle.dispose();
      }
    },
  );

  testWidgets(
    'typing input isolates rebuilds to ConversionCard without rebuilding sibling sections',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildApp());

      final Widget categoryBefore = tester.widget(
        find.byType(CategorySelector),
      );
      final Widget presetsBefore = tester.widget(
        find.byType(QuickPresetsSection),
      );
      final Widget historyBefore = tester.widget(find.byType(HistorySection));
      final Widget cardBefore = tester.widget(find.byType(ConversionCard));

      final Finder inputFinder = find.byKey(const Key('converter_input_field'));
      await tester.enterText(inputFinder, '37');
      await tester.pump();

      expect(find.text('98.6 °F'), findsOneWidget);
      expect(
        identical(cardBefore, tester.widget(find.byType(ConversionCard))),
        isFalse,
      );
      expect(
        identical(categoryBefore, tester.widget(find.byType(CategorySelector))),
        isTrue,
      );
      expect(
        identical(
          presetsBefore,
          tester.widget(find.byType(QuickPresetsSection)),
        ),
        isTrue,
      );
      expect(
        identical(historyBefore, tester.widget(find.byType(HistorySection))),
        isTrue,
      );

      // Typing a trailing decimal point keeps the existing output without churn.
      final Widget cardAfter37 = tester.widget(find.byType(ConversionCard));
      await tester.enterText(inputFinder, '37.');
      await tester.pump();
      expect(find.text('98.6 °F'), findsOneWidget);
      expect(
        identical(cardAfter37, tester.widget(find.byType(ConversionCard))),
        isTrue,
      );

      await tester.enterText(inputFinder, '37.5');
      await tester.pump();
      expect(find.text('99.5 °F'), findsOneWidget);

      // Saving history rebuilds only HistorySection, leaving Category/Presets untouched.
      await tester.tap(find.byKey(const Key('save_history_button')));
      await tester.pumpAndSettle();

      expect(find.text('37.5 °C = 99.5 °F'), findsOneWidget);
      expect(
        identical(historyBefore, tester.widget(find.byType(HistorySection))),
        isFalse,
      );
      expect(
        identical(categoryBefore, tester.widget(find.byType(CategorySelector))),
        isTrue,
      );
      expect(
        identical(
          presetsBefore,
          tester.widget(find.byType(QuickPresetsSection)),
        ),
        isTrue,
      );
    },
  );

  testWidgets(
    'supports Area and Volume categories, multi-unit comparison taps, and copy equation',
    (WidgetTester tester) async {
      String? copiedText;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (
            MethodCall call,
          ) async {
            if (call.method == 'Clipboard.setData') {
              final Map<Object?, Object?> args =
                  call.arguments as Map<Object?, Object?>;
              copiedText = args['text'] as String?;
            }
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await tester.pumpWidget(buildApp());

      // Switch to Area, enter 1 m², and tap comparison chip for hectare.
      await tester.tap(find.byKey(const Key('category_chip_area')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('converter_input_field')),
        '1',
      );
      await tester.pump();

      expect(find.text('10000 cm²'), findsOneWidget);
      expect(find.text('0.0001 ha'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('compare_unit_hectare')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('compare_unit_hectare')));
      await tester.pump();
      expect(find.text('0.0001 ha'), findsOneWidget);

      // Copy full conversion equation via copy_expression_button.
      await tester.ensureVisible(
        find.byKey(const Key('copy_expression_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('copy_expression_button')));
      await tester.pump();

      expect(copiedText, '1 m² = 0.0001 ha');
      expect(find.text('Đã sao chép: 1 m² = 0.0001 ha'), findsOneWidget);

      // Switch to Volume and verify conversion.
      await tester.ensureVisible(find.byKey(const Key('category_chip_volume')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('category_chip_volume')));
      await tester.pumpAndSettle();
      expect(find.text('1000 mL'), findsOneWidget);
    },
  );

  testWidgets(
    'supports pinning, copying, searching, filtering, and undoing history mutations',
    (WidgetTester tester) async {
      String? copiedText;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (
            MethodCall call,
          ) async {
            if (call.method == 'Clipboard.setData') {
              final Map<Object?, Object?> args =
                  call.arguments as Map<Object?, Object?>;
              copiedText = args['text'] as String?;
            }
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await tester.pumpWidget(buildApp());

      final Finder inputFinder = find.byKey(const Key('converter_input_field'));
      await tester.enterText(inputFinder, '37');
      await tester.pump();
      await tester.tap(find.byKey(const Key('save_history_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('category_chip_mass')));
      await tester.pumpAndSettle();
      await tester.enterText(inputFinder, '2');
      await tester.pump();
      await tester.tap(find.byKey(const Key('save_history_button')));
      await tester.pumpAndSettle();

      // Pin the older temperature entry (index 1) -> moves to index 0.
      final Finder pinSecond = find.byKey(const Key('pin_history_1'));
      await tester.ensureVisible(pinSecond);
      await tester.pumpAndSettle();
      await tester.tap(pinSecond);
      await tester.pumpAndSettle();

      expect(converterViewModel.history.first.isPinned, isTrue);
      expect(
        converterViewModel.history.first.category,
        UnitCategory.temperature,
      );
      expect(find.text('Xóa chưa ghim'), findsOneWidget);

      // Copy pinned history item directly.
      await tester.ensureVisible(find.byKey(const Key('copy_history_0')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('copy_history_0')));
      await tester.pumpAndSettle();
      expect(copiedText, '37 °C = 98.6 °F');

      // Filter by pinned.
      await tester.ensureVisible(
        find.byKey(const Key('history_filter_pinned')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('history_filter_pinned')));
      await tester.pumpAndSettle();
      expect(find.text('37 °C = 98.6 °F'), findsOneWidget);
      expect(find.text('2 kg = 2000 g'), findsNothing);

      // Reset to All and search by keyword.
      await tester.tap(find.byKey(const Key('history_filter_all')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('history_search_field')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('history_search_field')),
        '2000',
      );
      await tester.pumpAndSettle();
      expect(find.text('2 kg = 2000 g'), findsOneWidget);
      expect(find.text('37 °C = 98.6 °F'), findsNothing);

      await tester.tap(find.byKey(const Key('clear_history_search_button')));
      await tester.pumpAndSettle();
      expect(find.text('37 °C = 98.6 °F'), findsOneWidget);

      // Clear unpinned -> keeps pinned entry and offers Undo.
      await tester.ensureVisible(find.byKey(const Key('clear_history_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('clear_history_button')));
      await tester.pumpAndSettle();
      expect(find.text('37 °C = 98.6 °F'), findsOneWidget);
      expect(find.text('2 kg = 2000 g'), findsNothing);
      expect(find.text('Hoàn tác'), findsOneWidget);

      await tester.tap(find.text('Hoàn tác'));
      await tester.pumpAndSettle();
      expect(find.text('2 kg = 2000 g'), findsOneWidget);
    },
  );

  testWidgets(
    'renders all 5 categories, multi-unit comparison, and history controls without overflow on 320px at 1.5x scale',
    (WidgetTester tester) async {
      setViewportSize(tester, const Size(320, 640), textScale: 1.5);
      await fakeRepo.saveHistory(<ConversionHistoryEntry>[
        ConversionHistoryEntry(
          category: UnitCategory.temperature,
          inputValue: 37,
          fromUnit: TemperatureUnits.celsius,
          outputValue: 98.6,
          toUnit: TemperatureUnits.fahrenheit,
          timestamp: DateTime(2026, 12, 8, 16, 15),
          rawInput: '37',
          isPinned: true,
        ),
        ConversionHistoryEntry(
          category: UnitCategory.mass,
          inputValue: 2,
          fromUnit: MassUnits.kilogram,
          outputValue: 2000,
          toUnit: MassUnits.gram,
          timestamp: DateTime(2026, 12, 8, 16, 10),
          rawInput: '2',
        ),
      ]);
      await converterViewModel.initialize();

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      for (final UnitCategory category in UnitCategory.values) {
        final Finder chip = find.byKey(Key('category_chip_${category.name}'));
        await tester.ensureVisible(chip);
        await tester.pumpAndSettle();
        await tester.tap(chip);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      await tester.ensureVisible(
        find.byKey(const Key('converter_input_field')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('converter_input_field')),
        '5',
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'typing leading decimal point or signed decimal prefix does not show error',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildApp());

      final Finder inputFinder = find.byKey(const Key('converter_input_field'));

      await tester.enterText(inputFinder, '.');
      await tester.pump();
      expect(find.byKey(const Key('conversion_error_text')), findsNothing);
      expect(find.byKey(const Key('conversion_result_text')), findsNothing);

      await tester.enterText(inputFinder, '-.');
      await tester.pump();
      expect(find.byKey(const Key('conversion_error_text')), findsNothing);
      expect(find.byKey(const Key('conversion_result_text')), findsNothing);

      await tester.enterText(inputFinder, '-.5');
      await tester.pump();
      expect(find.byKey(const Key('conversion_error_text')), findsNothing);
      expect(find.text('31.1 °F'), findsOneWidget);
    },
  );
}

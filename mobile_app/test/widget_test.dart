import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/app.dart';
import 'package:stocktaking_app/data/repositories/preferences_repository.dart';
import 'package:stocktaking_app/domain/converters/converter_registry.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/ui/core/theme/theme_view_model.dart';
import 'package:stocktaking_app/ui/features/converter/view_models/converter_view_model.dart';

final class _FakePreferencesRepository
    implements ConversionHistoryRepository, ThemePreferenceRepository {
  List<ConversionHistoryEntry> _history = const <ConversionHistoryEntry>[];
  bool? _isDarkMode;

  @override
  Future<List<ConversionHistoryEntry>> loadHistory() async => _history;

  @override
  Future<void> saveHistory(List<ConversionHistoryEntry> entries) async {
    _history = List<ConversionHistoryEntry>.of(entries);
  }

  @override
  Future<bool?> loadIsDarkMode() async => _isDarkMode;

  @override
  Future<void> saveIsDarkMode(bool isDarkMode) async {
    _isDarkMode = isDarkMode;
  }
}

void main() {
  late _FakePreferencesRepository fakeRepo;
  late ConverterViewModel converterViewModel;
  late ThemeViewModel themeViewModel;

  setUp(() {
    fakeRepo = _FakePreferencesRepository();
    converterViewModel = ConverterViewModel(
      registry: ConverterRegistry.standard(),
      historyRepository: fakeRepo,
      clock: () => DateTime(2026, 12, 8, 16, 15),
    );
    themeViewModel = ThemeViewModel(repository: fakeRepo);
  });

  Widget buildApp() {
    return QuickUnitConverterApp(
      converterViewModel: converterViewModel,
      themeViewModel: themeViewModel,
    );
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

  testWidgets('shows validation error for invalid and negative values', (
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
  });

  testWidgets('saves conversion to history and clears history', (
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
}

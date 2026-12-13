import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';
import 'package:stocktaking_app/l10n/generated/app_localizations.dart';
import 'package:stocktaking_app/ui/core/l10n/app_language.dart';
import 'package:stocktaking_app/ui/core/l10n/converter_localizer.dart';
import 'package:stocktaking_app/ui/core/l10n/locale_view_model.dart';
import 'package:stocktaking_app/ui/core/theme/theme_view_model.dart';
import 'package:stocktaking_app/ui/features/converter/view_models/converter_view_model.dart';
import 'package:stocktaking_app/ui/features/converter/widgets/alternative_conversions_section.dart';
import 'package:stocktaking_app/ui/features/converter/widgets/category_selector.dart';
import 'package:stocktaking_app/ui/features/converter/widgets/conversion_card.dart';
import 'package:stocktaking_app/ui/features/converter/widgets/history_section.dart';
import 'package:stocktaking_app/ui/features/converter/widgets/quick_presets_section.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({
    super.key,
    required this.viewModel,
    required this.themeViewModel,
    required this.localeViewModel,
  });

  final ConverterViewModel viewModel;
  final ThemeViewModel themeViewModel;
  final LocaleViewModel localeViewModel;

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  static const double _maxContentWidth = 600.0;
  static const Duration _feedbackDuration = Duration(seconds: 3);
  static const Duration _scrollToTopDuration = Duration(milliseconds: 300);

  late final TextEditingController _inputController;
  late final FocusNode _inputFocusNode;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _inputController = TextEditingController(text: widget.viewModel.rawInput);
    _inputFocusNode = FocusNode();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _inputFocusNode.dispose();
    _inputController.dispose();
    super.dispose();
  }

  void _syncController(String text) {
    if (_inputController.text == text) {
      return;
    }
    _inputController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _runSafely(
    Future<void> Function() action, {
    required String contextLabel,
  }) {
    unawaited(_executeSafely(action, contextLabel: contextLabel));
  }

  Future<void> _executeSafely(
    Future<void> Function() action, {
    required String contextLabel,
  }) async {
    try {
      await action();
    } catch (error, stackTrace) {
      debugPrint('ConverterScreen.$contextLabel failed: $error\n$stackTrace');
    }
  }

  void _handleCategorySelected(UnitCategory category) {
    widget.viewModel.selectCategory(category);
    _syncController(widget.viewModel.rawInput);
  }

  Future<void> _copyTextToClipboard(AppLocalizations l10n, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) {
      return;
    }
    _showFeedback(l10n.copiedFeedback(text));
  }

  Future<void> _handleCopyResult(ConverterLocalizer localizer) async {
    final String? output = localizer.formatOutput(widget.viewModel.outcome);
    if (output == null) {
      return;
    }
    await _copyTextToClipboard(localizer.l10n, output);
  }

  Future<void> _handleCopyExpression(ConverterLocalizer localizer) async {
    final ConversionOutcome? outcome = widget.viewModel.outcome;
    if (outcome is! ConversionSuccess) {
      return;
    }
    await _copyTextToClipboard(
      localizer.l10n,
      localizer.formatExpression(outcome),
    );
  }

  Future<void> _handleCopyHistoryEntry(
    ConverterLocalizer localizer,
    ConversionHistoryEntry entry,
  ) async {
    await _copyTextToClipboard(
      localizer.l10n,
      localizer.formatHistorySummary(entry),
    );
  }

  Future<void> _handleDeleteHistoryAt(AppLocalizations l10n, int index) async {
    final List<ConversionHistoryEntry> previous = widget.viewModel.history;
    final ConversionHistoryEntry? removed = await widget.viewModel
        .removeHistoryAt(index);
    if (!mounted || removed == null) {
      return;
    }
    _showUndoFeedback(
      message: l10n.deletedHistoryFeedback,
      undoLabel: l10n.undoAction,
      onUndo: () => _runSafely(
        () => widget.viewModel.restoreHistorySnapshot(previous),
        contextLabel: 'undoDeleteHistory',
      ),
    );
  }

  Future<void> _handleClearHistory(AppLocalizations l10n) async {
    final bool includePinned = !widget.viewModel.hasUnpinnedHistory;
    final List<ConversionHistoryEntry> previous = await widget.viewModel
        .clearHistory(includePinned: includePinned);
    if (!mounted || previous.isEmpty) {
      return;
    }
    _showUndoFeedback(
      message: l10n.clearedHistoryFeedback,
      undoLabel: l10n.undoAction,
      onUndo: () => _runSafely(
        () => widget.viewModel.restoreHistorySnapshot(previous),
        contextLabel: 'undoClearHistory',
      ),
    );
  }

  Future<void> _handleSaveHistory(AppLocalizations l10n) async {
    final bool saved = await widget.viewModel.saveCurrentToHistory();
    if (!mounted || !saved) {
      return;
    }
    _showFeedback(l10n.savedToHistoryFeedback);
  }

  void _handlePresetSelected(QuickPreset preset) {
    widget.viewModel.applyPreset(preset);
    _syncController(widget.viewModel.rawInput);
  }

  void _handleClearInput() {
    widget.viewModel.clearInput();
    _syncController('');
    _inputFocusNode.requestFocus();
  }

  void _handleRestoreHistory(ConversionHistoryEntry entry) {
    widget.viewModel.restoreHistoryEntry(entry);
    _syncController(widget.viewModel.rawInput);
    _scrollToTop();
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients || _scrollController.offset <= 0) {
      return;
    }
    _runSafely(
      () => _scrollController.animateTo(
        0,
        duration: _scrollToTopDuration,
        curve: Curves.easeOutCubic,
      ),
      contextLabel: 'scrollToTop',
    );
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: _feedbackDuration,
        ),
      );
  }

  void _showUndoFeedback({
    required String message,
    required String undoLabel,
    required VoidCallback onUndo,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: _feedbackDuration,
          action: SnackBarAction(label: undoLabel, onPressed: onUndo),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final bool isDark = brightness == Brightness.dark;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: <Widget>[
          _LanguageMenuButton(
            tooltip: l10n.changeLanguageTooltip,
            activeLanguage: widget.localeViewModel.language,
            onSelected: (AppLanguage language) => _runSafely(
              () => widget.localeViewModel.selectLanguage(language),
              contextLabel: 'selectLanguage',
            ),
          ),
          IconButton(
            key: const Key('toggle_theme_button'),
            tooltip: isDark ? l10n.switchToLightTheme : l10n.switchToDarkTheme,
            onPressed: () => _runSafely(
              () => widget.themeViewModel.toggleTheme(brightness),
              contextLabel: 'toggleTheme',
            ),
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: SingleChildScrollView(
              key: const Key('converter_scroll_view'),
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _ListenableSelector<UnitCategory>(
                    listenable: widget.viewModel,
                    selector: () => widget.viewModel.selectedCategory,
                    builder: (BuildContext context, UnitCategory selected) {
                      return CategorySelector(
                        categories: widget.viewModel.categories,
                        selected: selected,
                        onSelected: _handleCategorySelected,
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  _ListenableSelector<_ConversionCardSnapshot>(
                    listenable: widget.viewModel,
                    selector: () => (
                      category: widget.viewModel.selectedCategory,
                      fromUnit: widget.viewModel.fromUnit,
                      toUnit: widget.viewModel.toUnit,
                      outcome: widget.viewModel.outcome,
                      hasInput: widget.viewModel.rawInput.isNotEmpty,
                    ),
                    builder:
                        (
                          BuildContext context,
                          _ConversionCardSnapshot snapshot,
                        ) {
                          final ConverterViewModel vm = widget.viewModel;
                          final ConverterLocalizer cardLocalizer =
                              ConverterLocalizer.of(context);
                          final AppLocalizations cardL10n = cardLocalizer.l10n;
                          return ConversionCard(
                            inputController: _inputController,
                            inputFocusNode: _inputFocusNode,
                            units: vm.availableUnits,
                            fromUnit: snapshot.fromUnit,
                            toUnit: snapshot.toUnit,
                            allowsSignedInput: vm.allowsSignedInput,
                            formula: cardLocalizer.formatFormula(
                              rawFormula: vm.formula,
                              fromUnit: snapshot.fromUnit,
                              toUnit: snapshot.toUnit,
                            ),
                            formattedOutput: cardLocalizer.formatOutput(
                              snapshot.outcome,
                            ),
                            errorMessage: cardLocalizer.errorMessage(
                              snapshot.outcome,
                              category: snapshot.category,
                              fromUnit: snapshot.fromUnit,
                            ),
                            onInputChanged: vm.updateInput,
                            onInputSubmitted: () => _runSafely(
                              () => _handleSaveHistory(cardL10n),
                              contextLabel: 'submitSaveHistory',
                            ),
                            onClearPressed: _handleClearInput,
                            onFromUnitChanged: vm.selectFromUnit,
                            onToUnitChanged: vm.selectToUnit,
                            onSwapPressed: vm.swapUnits,
                            onCopyPressed: () => _runSafely(
                              () => _handleCopyResult(cardLocalizer),
                              contextLabel: 'copyResult',
                            ),
                            onCopyExpressionPressed: () => _runSafely(
                              () => _handleCopyExpression(cardLocalizer),
                              contextLabel: 'copyExpression',
                            ),
                            onSavePressed: () => _runSafely(
                              () => _handleSaveHistory(cardL10n),
                              contextLabel: 'saveHistory',
                            ),
                          );
                        },
                  ),
                  _ListenableSelector<List<ConversionSuccess>>(
                    listenable: widget.viewModel,
                    selector: () => widget.viewModel.alternativeConversions,
                    builder:
                        (
                          BuildContext context,
                          List<ConversionSuccess> alternatives,
                        ) {
                          return AlternativeConversionsSection(
                            conversions: alternatives,
                            onUnitSelected: widget.viewModel.selectToUnit,
                          );
                        },
                  ),
                  const SizedBox(height: 20),
                  _ListenableSelector<UnitCategory>(
                    listenable: widget.viewModel,
                    selector: () => widget.viewModel.selectedCategory,
                    builder: (BuildContext context, _) {
                      return QuickPresetsSection(
                        presets: widget.viewModel.presets,
                        onPresetSelected: _handlePresetSelected,
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  _ListenableSelector<List<ConversionHistoryEntry>>(
                    listenable: widget.viewModel,
                    selector: () => widget.viewModel.history,
                    builder:
                        (
                          BuildContext context,
                          List<ConversionHistoryEntry> history,
                        ) {
                          final ConverterLocalizer historyLocalizer =
                              ConverterLocalizer.of(context);
                          return HistorySection(
                            entries: history,
                            onEntryTapped: _handleRestoreHistory,
                            onTogglePin: (int index) => _runSafely(
                              () => widget.viewModel.toggleHistoryPin(index),
                              contextLabel: 'toggleHistoryPin',
                            ),
                            onCopyEntry: (ConversionHistoryEntry entry) =>
                                _runSafely(
                                  () => _handleCopyHistoryEntry(
                                    historyLocalizer,
                                    entry,
                                  ),
                                  contextLabel: 'copyHistoryEntry',
                                ),
                            onDeleteAt: (int index) => _runSafely(
                              () => _handleDeleteHistoryAt(
                                historyLocalizer.l10n,
                                index,
                              ),
                              contextLabel: 'removeHistoryAt',
                            ),
                            onClearAll: () => _runSafely(
                              () => _handleClearHistory(historyLocalizer.l10n),
                              contextLabel: 'clearHistory',
                            ),
                          );
                        },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

typedef _ConversionCardSnapshot = ({
  UnitCategory category,
  MeasurementUnit fromUnit,
  MeasurementUnit toUnit,
  ConversionOutcome? outcome,
  bool hasInput,
});

class _ListenableSelector<T> extends StatefulWidget {
  const _ListenableSelector({
    required this.listenable,
    required this.selector,
    required this.builder,
  });

  final Listenable listenable;
  final T Function() selector;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<_ListenableSelector<T>> createState() => _ListenableSelectorState<T>();
}

class _ListenableSelectorState<T> extends State<_ListenableSelector<T>> {
  late T _value;

  @override
  void initState() {
    super.initState();
    _value = widget.selector();
    widget.listenable.addListener(_onChanged);
  }

  @override
  void didUpdateWidget(covariant _ListenableSelector<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.listenable != widget.listenable) {
      oldWidget.listenable.removeListener(_onChanged);
      widget.listenable.addListener(_onChanged);
    }
    _value = widget.selector();
  }

  @override
  void dispose() {
    widget.listenable.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    final T nextValue = widget.selector();
    if (nextValue != _value) {
      setState(() {
        _value = nextValue;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _value);
  }
}

class _LanguageMenuButton extends StatelessWidget {
  const _LanguageMenuButton({
    required this.tooltip,
    required this.activeLanguage,
    required this.onSelected,
  });

  final String tooltip;
  final AppLanguage activeLanguage;
  final ValueChanged<AppLanguage> onSelected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return PopupMenuButton<AppLanguage>(
      key: const Key('change_language_button'),
      tooltip: tooltip,
      icon: const Icon(Icons.language_rounded),
      onSelected: onSelected,
      itemBuilder: (BuildContext context) {
        return AppLanguage.values
            .map(
              (AppLanguage language) => PopupMenuItem<AppLanguage>(
                key: Key('language_option_${language.languageCode}'),
                value: language,
                child: Row(
                  children: <Widget>[
                    Expanded(child: Text(language.nativeName)),
                    if (language == activeLanguage)
                      Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                  ],
                ),
              ),
            )
            .toList(growable: false);
      },
    );
  }
}

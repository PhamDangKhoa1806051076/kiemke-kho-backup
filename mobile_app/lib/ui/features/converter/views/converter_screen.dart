import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';
import 'package:stocktaking_app/l10n/generated/app_localizations.dart';
import 'package:stocktaking_app/ui/core/l10n/app_language.dart';
import 'package:stocktaking_app/ui/core/l10n/converter_localizer.dart';
import 'package:stocktaking_app/ui/core/l10n/locale_view_model.dart';
import 'package:stocktaking_app/ui/core/theme/theme_view_model.dart';
import 'package:stocktaking_app/ui/features/converter/view_models/converter_view_model.dart';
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

  Future<void> _handleCopyResult(ConverterLocalizer localizer) async {
    final String? output = localizer.formatOutput(widget.viewModel.outcome);
    if (output == null) {
      return;
    }
    await Clipboard.setData(ClipboardData(text: output));
    if (!mounted) {
      return;
    }
    _showFeedback(localizer.l10n.copiedFeedback(output));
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

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final bool isDark = brightness == Brightness.dark;
    final ConverterLocalizer localizer = ConverterLocalizer.of(context);
    final AppLocalizations l10n = localizer.l10n;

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
        child: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (BuildContext context, _) {
            final ConverterViewModel vm = widget.viewModel;
            return Align(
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
                      CategorySelector(
                        categories: vm.categories,
                        selected: vm.selectedCategory,
                        onSelected: _handleCategorySelected,
                      ),
                      const SizedBox(height: 16),
                      ConversionCard(
                        inputController: _inputController,
                        inputFocusNode: _inputFocusNode,
                        units: vm.availableUnits,
                        fromUnit: vm.fromUnit,
                        toUnit: vm.toUnit,
                        allowsSignedInput: vm.allowsSignedInput,
                        formula: localizer.formatFormula(
                          rawFormula: vm.formula,
                          fromUnit: vm.fromUnit,
                          toUnit: vm.toUnit,
                        ),
                        formattedOutput: localizer.formatOutput(vm.outcome),
                        errorMessage: localizer.errorMessage(
                          vm.outcome,
                          category: vm.selectedCategory,
                          fromUnit: vm.fromUnit,
                        ),
                        onInputChanged: vm.updateInput,
                        onInputSubmitted: () => _runSafely(
                          () => _handleSaveHistory(l10n),
                          contextLabel: 'submitSaveHistory',
                        ),
                        onClearPressed: _handleClearInput,
                        onFromUnitChanged: vm.selectFromUnit,
                        onToUnitChanged: vm.selectToUnit,
                        onSwapPressed: vm.swapUnits,
                        onCopyPressed: () => _runSafely(
                          () => _handleCopyResult(localizer),
                          contextLabel: 'copyResult',
                        ),
                        onSavePressed: () => _runSafely(
                          () => _handleSaveHistory(l10n),
                          contextLabel: 'saveHistory',
                        ),
                      ),
                      const SizedBox(height: 20),
                      QuickPresetsSection(
                        presets: vm.presets,
                        onPresetSelected: _handlePresetSelected,
                      ),
                      const SizedBox(height: 24),
                      HistorySection(
                        entries: vm.history,
                        onEntryTapped: _handleRestoreHistory,
                        onDeleteAt: (int index) => _runSafely(
                          () => vm.removeHistoryAt(index),
                          contextLabel: 'removeHistoryAt',
                        ),
                        onClearAll: () => _runSafely(
                          vm.clearHistory,
                          contextLabel: 'clearHistory',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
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

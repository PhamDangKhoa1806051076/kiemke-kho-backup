import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';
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
  });

  final ConverterViewModel viewModel;
  final ThemeViewModel themeViewModel;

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

  Future<void> _handleCopyResult() async {
    final String? output = widget.viewModel.formattedOutput;
    if (output == null) {
      return;
    }
    await Clipboard.setData(ClipboardData(text: output));
    if (!mounted) {
      return;
    }
    _showFeedback('Đã sao chép: $output');
  }

  Future<void> _handleSaveHistory() async {
    final bool saved = await widget.viewModel.saveCurrentToHistory();
    if (!mounted || !saved) {
      return;
    }
    _showFeedback('Đã lưu vào lịch sử');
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Đổi Đơn Vị Nhanh'),
        actions: <Widget>[
          IconButton(
            key: const Key('toggle_theme_button'),
            tooltip: isDark
                ? 'Chuyển sang giao diện sáng'
                : 'Chuyển sang giao diện tối',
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
                        formula: vm.formula,
                        formattedOutput: vm.formattedOutput,
                        errorMessage: vm.errorMessage,
                        onInputChanged: vm.updateInput,
                        onInputSubmitted: () => _runSafely(
                          _handleSaveHistory,
                          contextLabel: 'submitSaveHistory',
                        ),
                        onClearPressed: _handleClearInput,
                        onFromUnitChanged: vm.selectFromUnit,
                        onToUnitChanged: vm.selectToUnit,
                        onSwapPressed: vm.swapUnits,
                        onCopyPressed: () => _runSafely(
                          _handleCopyResult,
                          contextLabel: 'copyResult',
                        ),
                        onSavePressed: () => _runSafely(
                          _handleSaveHistory,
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

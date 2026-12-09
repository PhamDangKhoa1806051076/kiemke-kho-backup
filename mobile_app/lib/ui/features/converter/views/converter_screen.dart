import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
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

  late final TextEditingController _inputController;

  @override
  void initState() {
    super.initState();
    _inputController = TextEditingController(text: widget.viewModel.rawInput);
  }

  @override
  void dispose() {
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
  }

  void _handleRestoreHistory(ConversionHistoryEntry entry) {
    widget.viewModel.restoreHistoryEntry(entry);
    _syncController(widget.viewModel.rawInput);
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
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
            onPressed: () {
              unawaited(widget.themeViewModel.toggleTheme(brightness));
            },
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
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      CategorySelector(
                        categories: vm.categories,
                        selected: vm.selectedCategory,
                        onSelected: vm.selectCategory,
                      ),
                      const SizedBox(height: 16),
                      ConversionCard(
                        inputController: _inputController,
                        units: vm.availableUnits,
                        fromUnit: vm.fromUnit,
                        toUnit: vm.toUnit,
                        allowsSignedInput: vm.allowsSignedInput,
                        formula: vm.formula,
                        formattedOutput: vm.formattedOutput,
                        errorMessage: vm.errorMessage,
                        onInputChanged: vm.updateInput,
                        onInputSubmitted: () => unawaited(_handleSaveHistory()),
                        onClearPressed: _handleClearInput,
                        onFromUnitChanged: vm.selectFromUnit,
                        onToUnitChanged: vm.selectToUnit,
                        onSwapPressed: vm.swapUnits,
                        onCopyPressed: () => unawaited(_handleCopyResult()),
                        onSavePressed: () => unawaited(_handleSaveHistory()),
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
                        onDeleteAt: (int index) =>
                            unawaited(vm.removeHistoryAt(index)),
                        onClearAll: () => unawaited(vm.clearHistory()),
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

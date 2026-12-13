import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/l10n/generated/app_localizations.dart';
import 'package:stocktaking_app/ui/core/l10n/converter_localizer.dart';
import 'package:stocktaking_app/ui/core/theme/app_theme.dart';

/// Enforces clean decimal numeric input and blocks scientific notation/noise.
final class NumericInputFormatter extends TextInputFormatter {
  const NumericInputFormatter({required this.allowNegative});

  static final RegExp _signedPattern = RegExp(r'^-?\d*\.?\d*$');
  static final RegExp _unsignedPattern = RegExp(r'^\d*\.?\d*$');

  final bool allowNegative;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String trimmedText = newValue.text.trim();
    final String normalizedText = trimmedText.replaceAll(',', '.');
    final RegExp pattern = allowNegative ? _signedPattern : _unsignedPattern;
    if (!pattern.hasMatch(normalizedText)) {
      return oldValue;
    }
    if (normalizedText == newValue.text) {
      return newValue;
    }
    if (normalizedText.length == newValue.text.length) {
      return newValue.copyWith(text: normalizedText);
    }

    final int leadingWhitespace =
        newValue.text.length - newValue.text.trimLeft().length;
    final int baseOffset = (newValue.selection.baseOffset - leadingWhitespace)
        .clamp(0, normalizedText.length);
    final int extentOffset =
        (newValue.selection.extentOffset - leadingWhitespace).clamp(
          0,
          normalizedText.length,
        );
    return TextEditingValue(
      text: normalizedText,
      selection: TextSelection(
        baseOffset: baseOffset,
        extentOffset: extentOffset,
      ),
    );
  }
}

class ConversionCard extends StatelessWidget {
  const ConversionCard({
    super.key,
    required this.inputController,
    this.inputFocusNode,
    required this.units,
    required this.fromUnit,
    required this.toUnit,
    required this.allowsSignedInput,
    required this.formula,
    required this.formattedOutput,
    required this.errorMessage,
    required this.onInputChanged,
    required this.onInputSubmitted,
    required this.onClearPressed,
    required this.onFromUnitChanged,
    required this.onToUnitChanged,
    required this.onSwapPressed,
    required this.onCopyPressed,
    this.onCopyExpressionPressed,
    required this.onSavePressed,
  });

  static const int _maxInputLength = 20;
  static const List<TextInputFormatter> _signedInputFormatters =
      <TextInputFormatter>[NumericInputFormatter(allowNegative: true)];
  static const List<TextInputFormatter> _unsignedInputFormatters =
      <TextInputFormatter>[NumericInputFormatter(allowNegative: false)];
  static const TextInputType _signedKeyboardType =
      TextInputType.numberWithOptions(decimal: true, signed: true);
  static const TextInputType _unsignedKeyboardType =
      TextInputType.numberWithOptions(decimal: true, signed: false);

  final TextEditingController inputController;
  final FocusNode? inputFocusNode;
  final List<MeasurementUnit> units;
  final MeasurementUnit fromUnit;
  final MeasurementUnit toUnit;
  final bool allowsSignedInput;
  final String formula;
  final String? formattedOutput;
  final String? errorMessage;
  final ValueChanged<String> onInputChanged;
  final VoidCallback onInputSubmitted;
  final VoidCallback onClearPressed;
  final ValueChanged<MeasurementUnit> onFromUnitChanged;
  final ValueChanged<MeasurementUnit> onToUnitChanged;
  final VoidCallback onSwapPressed;
  final VoidCallback onCopyPressed;
  final VoidCallback? onCopyExpressionPressed;
  final VoidCallback onSavePressed;

  static Widget? _hideCharacterCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) {
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final ConverterLocalizer localizer = ConverterLocalizer.of(context);
    final AppLocalizations l10n = localizer.l10n;
    final bool hasError = errorMessage != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _UnitPickerSection(
              units: units,
              fromUnit: fromUnit,
              toUnit: toUnit,
              localizer: localizer,
              onFromUnitChanged: onFromUnitChanged,
              onToUnitChanged: onToUnitChanged,
              onSwapPressed: onSwapPressed,
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('converter_input_field'),
              controller: inputController,
              focusNode: inputFocusNode,
              onChanged: onInputChanged,
              onSubmitted: (_) => onInputSubmitted(),
              textInputAction: TextInputAction.done,
              maxLength: _maxInputLength,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              buildCounter: _hideCharacterCounter,
              inputFormatters: allowsSignedInput
                  ? _signedInputFormatters
                  : _unsignedInputFormatters,
              keyboardType: allowsSignedInput
                  ? _signedKeyboardType
                  : _unsignedKeyboardType,
              style: Theme.of(context).textTheme.titleLarge,
              decoration: InputDecoration(
                labelText: l10n.inputValueLabel(localizer.unitName(fromUnit)),
                hintText: l10n.inputValueHint,
                suffixText: localizer.unitSymbol(fromUnit),
                error: hasError
                    ? _InputErrorBanner(message: errorMessage!)
                    : null,
                suffixIcon: inputController.text.isEmpty
                    ? null
                    : IconButton(
                        key: const Key('clear_input_button'),
                        tooltip: l10n.clearValueTooltip,
                        onPressed: onClearPressed,
                        icon: const Icon(Icons.clear_rounded),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            _ResultDisplayBox(
              toUnitName: localizer.unitName(toUnit),
              l10n: l10n,
              formattedOutput: formattedOutput,
              hasError: hasError,
              onCopyPressed: onCopyPressed,
              onSavePressed: onSavePressed,
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Icon(
                  Icons.functions_rounded,
                  size: 16,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.formulaLabel(formula),
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
                if (!hasError &&
                    formattedOutput != null &&
                    onCopyExpressionPressed != null)
                  IconButton(
                    key: const Key('copy_expression_button'),
                    tooltip: l10n.copyExpressionTooltip,
                    onPressed: onCopyExpressionPressed,
                    color: colors.onSurfaceVariant,
                    icon: const Icon(Icons.copy_all_rounded, size: 20),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InputErrorBanner extends StatelessWidget {
  const _InputErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              Icons.error_outline_rounded,
              size: 18,
              color: colors.error,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              message,
              key: const Key('conversion_error_text'),
              style: textTheme.bodyMedium?.copyWith(
                color: colors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnitPickerSection extends StatelessWidget {
  const _UnitPickerSection({
    required this.units,
    required this.fromUnit,
    required this.toUnit,
    required this.localizer,
    required this.onFromUnitChanged,
    required this.onToUnitChanged,
    required this.onSwapPressed,
  });

  static const double _horizontalLayoutMinWidth = 460.0;
  static const double _maxHorizontalTextScale = 1.15;

  final List<MeasurementUnit> units;
  final MeasurementUnit fromUnit;
  final MeasurementUnit toUnit;
  final ConverterLocalizer localizer;
  final ValueChanged<MeasurementUnit> onFromUnitChanged;
  final ValueChanged<MeasurementUnit> onToUnitChanged;
  final VoidCallback onSwapPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final AppLocalizations l10n = localizer.l10n;
    final double textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool useHorizontalLayout =
            constraints.maxWidth >= _horizontalLayoutMinWidth &&
            textScale <= _maxHorizontalTextScale;

        final Widget fromDropdown = _UnitDropdown(
          dropdownKey: const Key('from_unit_dropdown'),
          label: l10n.fromUnitLabel,
          value: fromUnit,
          units: units,
          localizer: localizer,
          onChanged: onFromUnitChanged,
        );
        final Widget toDropdown = _UnitDropdown(
          dropdownKey: const Key('to_unit_dropdown'),
          label: l10n.toUnitLabel,
          value: toUnit,
          units: units,
          localizer: localizer,
          onChanged: onToUnitChanged,
        );
        final Widget swapButton = IconButton.filledTonal(
          key: const Key('swap_units_button'),
          tooltip: l10n.swapUnitsTooltip,
          onPressed: onSwapPressed,
          style: IconButton.styleFrom(
            backgroundColor: colors.secondaryContainer,
            foregroundColor: colors.onSecondaryContainer,
          ),
          icon: Icon(
            useHorizontalLayout
                ? Icons.swap_horiz_rounded
                : Icons.swap_vert_rounded,
          ),
        );

        if (useHorizontalLayout) {
          return Row(
            children: <Widget>[
              Expanded(child: fromDropdown),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: swapButton,
              ),
              Expanded(child: toDropdown),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            fromDropdown,
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: <Widget>[
                  Expanded(child: Divider(color: colors.outlineVariant)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: swapButton,
                  ),
                  Expanded(child: Divider(color: colors.outlineVariant)),
                ],
              ),
            ),
            toDropdown,
          ],
        );
      },
    );
  }
}

class _UnitDropdown extends StatelessWidget {
  const _UnitDropdown({
    required this.dropdownKey,
    required this.label,
    required this.value,
    required this.units,
    required this.localizer,
    required this.onChanged,
  });

  final Key dropdownKey;
  final String label;
  final MeasurementUnit value;
  final List<MeasurementUnit> units;
  final ConverterLocalizer localizer;
  final ValueChanged<MeasurementUnit> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<MeasurementUnit>(
      key: dropdownKey,
      initialValue: value,
      isExpanded: true,
      borderRadius: BorderRadius.circular(AppTheme.fieldRadius),
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      items: units
          .map(
            (MeasurementUnit unit) => DropdownMenuItem<MeasurementUnit>(
              value: unit,
              child: Text(
                localizer.unitDisplayLabel(unit),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(growable: false),
      onChanged: (MeasurementUnit? selected) {
        if (selected != null) {
          onChanged(selected);
        }
      },
    );
  }
}

class _ResultDisplayBox extends StatelessWidget {
  const _ResultDisplayBox({
    required this.toUnitName,
    required this.l10n,
    required this.formattedOutput,
    required this.hasError,
    required this.onCopyPressed,
    required this.onSavePressed,
  });

  final String toUnitName;
  final AppLocalizations l10n;
  final String? formattedOutput;
  final bool hasError;
  final VoidCallback onCopyPressed;
  final VoidCallback onSavePressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool hasOutput = !hasError && formattedOutput != null;

    final Color backgroundColor = hasError
        ? colors.errorContainer
        : colors.primaryContainer;
    final Color foregroundColor = hasError
        ? colors.onErrorContainer
        : colors.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.fieldRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (hasError)
            _buildErrorPlaceholder(
              textTheme: textTheme,
              foregroundColor: foregroundColor,
            )
          else if (hasOutput)
            _buildValidResult(
              textTheme: textTheme,
              foregroundColor: foregroundColor,
            )
          else
            _buildEmptyPrompt(
              textTheme: textTheme,
              foregroundColor: foregroundColor,
            ),
        ],
      ),
    );
  }

  Widget _buildErrorPlaceholder({
    required TextTheme textTheme,
    required Color foregroundColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(Icons.error_outline_rounded, size: 18, color: foregroundColor),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.invalidValueTitle,
                style: textTheme.labelMedium?.copyWith(
                  color: foregroundColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          l10n.invalidValueHint,
          style: textTheme.bodyMedium?.copyWith(color: foregroundColor),
        ),
      ],
    );
  }

  Widget _buildValidResult({
    required TextTheme textTheme,
    required Color foregroundColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.resultLabel(toUnitName),
                  style: textTheme.labelMedium?.copyWith(
                    color: foregroundColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  formattedOutput!,
                  key: const Key('conversion_result_text'),
                  style: textTheme.headlineMedium?.copyWith(
                    color: foregroundColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          key: const Key('copy_result_button'),
          tooltip: l10n.copyResultTooltip,
          onPressed: onCopyPressed,
          color: foregroundColor,
          icon: const Icon(Icons.copy_rounded),
        ),
        IconButton(
          key: const Key('save_history_button'),
          tooltip: l10n.saveHistoryTooltip,
          onPressed: onSavePressed,
          color: foregroundColor,
          icon: const Icon(Icons.bookmark_add_outlined),
        ),
      ],
    );
  }

  Widget _buildEmptyPrompt({
    required TextTheme textTheme,
    required Color foregroundColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.resultLabel(toUnitName),
          style: textTheme.labelMedium?.copyWith(color: foregroundColor),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.emptyResultPrompt,
          style: textTheme.bodyMedium?.copyWith(
            color: foregroundColor.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }
}

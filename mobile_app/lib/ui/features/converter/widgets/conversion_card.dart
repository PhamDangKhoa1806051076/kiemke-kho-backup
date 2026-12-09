import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/ui/core/theme/app_theme.dart';

class ConversionCard extends StatelessWidget {
  const ConversionCard({
    super.key,
    required this.inputController,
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
    required this.onSavePressed,
  });

  final TextEditingController inputController;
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
  final VoidCallback onSavePressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _UnitPickerRow(
              units: units,
              fromUnit: fromUnit,
              toUnit: toUnit,
              onFromUnitChanged: onFromUnitChanged,
              onToUnitChanged: onToUnitChanged,
              onSwapPressed: onSwapPressed,
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('converter_input_field'),
              controller: inputController,
              onChanged: onInputChanged,
              onSubmitted: (_) => onInputSubmitted(),
              textInputAction: TextInputAction.done,
              keyboardType: TextInputType.numberWithOptions(
                decimal: true,
                signed: allowsSignedInput,
              ),
              style: Theme.of(context).textTheme.titleLarge,
              decoration: InputDecoration(
                labelText: 'Nhập giá trị (${fromUnit.name})',
                hintText: 'Ví dụ: 37',
                suffixText: fromUnit.symbol,
                suffixIcon: inputController.text.isEmpty
                    ? null
                    : IconButton(
                        key: const Key('clear_input_button'),
                        tooltip: 'Xóa giá trị',
                        onPressed: onClearPressed,
                        icon: const Icon(Icons.clear_rounded),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            _ResultDisplayBox(
              toUnit: toUnit,
              formattedOutput: formattedOutput,
              errorMessage: errorMessage,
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
                    'Công thức: $formula',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitPickerRow extends StatelessWidget {
  const _UnitPickerRow({
    required this.units,
    required this.fromUnit,
    required this.toUnit,
    required this.onFromUnitChanged,
    required this.onToUnitChanged,
    required this.onSwapPressed,
  });

  final List<MeasurementUnit> units;
  final MeasurementUnit fromUnit;
  final MeasurementUnit toUnit;
  final ValueChanged<MeasurementUnit> onFromUnitChanged;
  final ValueChanged<MeasurementUnit> onToUnitChanged;
  final VoidCallback onSwapPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Row(
      children: <Widget>[
        Expanded(
          child: _UnitDropdown(
            dropdownKey: const Key('from_unit_dropdown'),
            label: 'Từ',
            value: fromUnit,
            units: units,
            onChanged: onFromUnitChanged,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: IconButton.filledTonal(
            key: const Key('swap_units_button'),
            tooltip: 'Đảo chiều đơn vị',
            onPressed: onSwapPressed,
            style: IconButton.styleFrom(
              backgroundColor: colors.secondaryContainer,
              foregroundColor: colors.onSecondaryContainer,
            ),
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
        ),
        Expanded(
          child: _UnitDropdown(
            dropdownKey: const Key('to_unit_dropdown'),
            label: 'Sang',
            value: toUnit,
            units: units,
            onChanged: onToUnitChanged,
          ),
        ),
      ],
    );
  }
}

class _UnitDropdown extends StatelessWidget {
  const _UnitDropdown({
    required this.dropdownKey,
    required this.label,
    required this.value,
    required this.units,
    required this.onChanged,
  });

  final Key dropdownKey;
  final String label;
  final MeasurementUnit value;
  final List<MeasurementUnit> units;
  final ValueChanged<MeasurementUnit> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<MeasurementUnit>(
          key: dropdownKey,
          value: value,
          isExpanded: true,
          borderRadius: BorderRadius.circular(AppTheme.fieldRadius),
          items: units
              .map(
                (MeasurementUnit unit) => DropdownMenuItem<MeasurementUnit>(
                  value: unit,
                  child: Text(
                    '${unit.name} (${unit.symbol})',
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
        ),
      ),
    );
  }
}

class _ResultDisplayBox extends StatelessWidget {
  const _ResultDisplayBox({
    required this.toUnit,
    required this.formattedOutput,
    required this.errorMessage,
    required this.onCopyPressed,
    required this.onSavePressed,
  });

  final MeasurementUnit toUnit;
  final String? formattedOutput;
  final String? errorMessage;
  final VoidCallback onCopyPressed;
  final VoidCallback onSavePressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool hasError = errorMessage != null;
    final bool hasOutput = formattedOutput != null;

    final Color backgroundColor = hasError
        ? colors.errorContainer
        : colors.primaryContainer.withValues(alpha: 0.65);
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
          Text(
            hasError ? 'Giá trị chưa hợp lệ' : 'Kết quả (${toUnit.name})',
            style: textTheme.labelMedium?.copyWith(color: foregroundColor),
          ),
          const SizedBox(height: 6),
          if (hasError)
            Text(
              errorMessage!,
              key: const Key('conversion_error_text'),
              style: textTheme.bodyLarge?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w600,
              ),
            )
          else if (hasOutput)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: SelectableText(
                    formattedOutput!,
                    key: const Key('conversion_result_text'),
                    style: textTheme.headlineMedium?.copyWith(
                      color: foregroundColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('copy_result_button'),
                  tooltip: 'Sao chép kết quả',
                  onPressed: onCopyPressed,
                  color: foregroundColor,
                  icon: const Icon(Icons.copy_rounded),
                ),
                IconButton(
                  key: const Key('save_history_button'),
                  tooltip: 'Lưu vào lịch sử',
                  onPressed: onSavePressed,
                  color: foregroundColor,
                  icon: const Icon(Icons.bookmark_add_outlined),
                ),
              ],
            )
          else
            Text(
              'Nhập giá trị ở trên để xem kết quả ngay',
              style: textTheme.bodyMedium?.copyWith(
                color: foregroundColor.withValues(alpha: 0.8),
              ),
            ),
        ],
      ),
    );
  }
}

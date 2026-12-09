import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/domain/services/number_formatter.dart';

class QuickPresetsSection extends StatelessWidget {
  const QuickPresetsSection({
    super.key,
    required this.presets,
    required this.onPresetSelected,
  });

  static const double _minTapTargetExtent = 48.0;

  final List<QuickPreset> presets;
  final ValueChanged<QuickPreset> onPresetSelected;

  @override
  Widget build(BuildContext context) {
    if (presets.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            'Mốc tham khảo nhanh',
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: presets
              .map(
                (QuickPreset preset) => ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: _minTapTargetExtent,
                    minHeight: _minTapTargetExtent,
                  ),
                  child: ActionChip(
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    label: Text(_chipLabel(preset)),
                    onPressed: () => onPresetSelected(preset),
                  ),
                ),
              )
              .toList(growable: false),
        ),
      ],
    );
  }

  String _chipLabel(QuickPreset preset) {
    final String valueText =
        '${NumberFormatter.format(preset.value)} ${preset.unit.symbol}';
    if (preset.label == valueText) {
      return valueText;
    }
    return '${preset.label} ($valueText)';
  }
}

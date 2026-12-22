import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/domain/models/quick_preset.dart';
import 'package:stocktaking_app/ui/core/l10n/converter_localizer.dart';

class QuickPresetsSection extends StatelessWidget {
  const QuickPresetsSection({
    super.key,
    required this.presets,
    required this.onPresetSelected,
  });

  static const double _minTapTargetExtent = 48.0;
  static const BoxConstraints _tapTargetConstraints = BoxConstraints(
    minWidth: _minTapTargetExtent,
    minHeight: _minTapTargetExtent,
  );

  final List<QuickPreset> presets;
  final ValueChanged<QuickPreset> onPresetSelected;

  @override
  Widget build(BuildContext context) {
    if (presets.isEmpty) {
      return const SizedBox.shrink();
    }

    final ConverterLocalizer localizer = ConverterLocalizer.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            localizer.l10n.quickPresetsHeader,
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
                  constraints: _tapTargetConstraints,
                  child: ActionChip(
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    label: Text(localizer.presetChipLabel(preset)),
                    onPressed: () => onPresetSelected(preset),
                  ),
                ),
              )
              .toList(growable: false),
        ),
      ],
    );
  }
}

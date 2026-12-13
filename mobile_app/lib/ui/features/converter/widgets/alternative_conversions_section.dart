import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/measurement_unit.dart';
import 'package:stocktaking_app/domain/services/number_formatter.dart';
import 'package:stocktaking_app/ui/core/l10n/converter_localizer.dart';

class AlternativeConversionsSection extends StatelessWidget {
  const AlternativeConversionsSection({
    super.key,
    required this.conversions,
    required this.onUnitSelected,
  });

  static const double _minTapTargetExtent = 48.0;

  final List<ConversionSuccess> conversions;
  final ValueChanged<MeasurementUnit> onUnitSelected;

  @override
  Widget build(BuildContext context) {
    if (conversions.isEmpty) {
      return const SizedBox.shrink();
    }

    final ConverterLocalizer localizer = ConverterLocalizer.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              localizer.l10n.quickCompareHeader,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: conversions
                .map(
                  (ConversionSuccess item) => ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: _minTapTargetExtent,
                      minHeight: _minTapTargetExtent,
                    ),
                    child: ActionChip(
                      key: Key('compare_unit_${item.toUnit.id}'),
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      tooltip: localizer.unitDisplayLabel(item.toUnit),
                      label: Text(
                        '${NumberFormatter.format(item.outputValue)} ${localizer.unitSymbol(item.toUnit)}',
                      ),
                      onPressed: () => onUnitSelected(item.toUnit),
                    ),
                  ),
                )
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}

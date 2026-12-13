import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';
import 'package:stocktaking_app/ui/core/l10n/converter_localizer.dart';

class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  static const double _minTapTargetExtent = 48.0;

  final List<UnitCategory> categories;
  final UnitCategory selected;
  final ValueChanged<UnitCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final ConverterLocalizer localizer = ConverterLocalizer.of(context);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories
          .map((UnitCategory category) {
            final bool isSelected = category == selected;
            return ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: _minTapTargetExtent,
                minHeight: _minTapTargetExtent,
              ),
              child: ChoiceChip(
                key: Key('category_chip_${category.name}'),
                showCheckmark: false,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                selected: isSelected,
                selectedColor: colors.secondaryContainer,
                side: BorderSide(
                  color: isSelected ? colors.primary : colors.outline,
                  width: isSelected ? 1.5 : 1.0,
                ),
                avatar: Icon(
                  _iconFor(category),
                  size: 18,
                  color: isSelected
                      ? colors.onSecondaryContainer
                      : colors.onSurfaceVariant,
                ),
                label: Text(
                  localizer.categoryLabel(category),
                  style: TextStyle(
                    color: isSelected
                        ? colors.onSecondaryContainer
                        : colors.onSurface,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
                onSelected: (bool nextSelected) {
                  if (nextSelected && !isSelected) {
                    onSelected(category);
                  }
                },
              ),
            );
          })
          .toList(growable: false),
    );
  }

  IconData _iconFor(UnitCategory category) {
    return switch (category) {
      UnitCategory.temperature => Icons.thermostat_rounded,
      UnitCategory.mass => Icons.scale_rounded,
      UnitCategory.length => Icons.straighten_rounded,
      UnitCategory.area => Icons.square_foot_rounded,
      UnitCategory.volume => Icons.water_drop_rounded,
    };
  }
}

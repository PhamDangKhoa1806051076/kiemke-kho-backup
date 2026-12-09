import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';

class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<UnitCategory> categories;
  final UnitCategory selected;
  final ValueChanged<UnitCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<UnitCategory>(
        showSelectedIcon: false,
        segments: categories
            .map(
              (UnitCategory category) => ButtonSegment<UnitCategory>(
                value: category,
                label: Text(
                  category.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                icon: Icon(_iconFor(category), size: 18),
              ),
            )
            .toList(growable: false),
        selected: <UnitCategory>{selected},
        onSelectionChanged: (Set<UnitCategory> selection) {
          if (selection.isNotEmpty) {
            onSelected(selection.first);
          }
        },
      ),
    );
  }

  IconData _iconFor(UnitCategory category) {
    return switch (category) {
      UnitCategory.temperature => Icons.thermostat_rounded,
      UnitCategory.mass => Icons.scale_rounded,
      UnitCategory.length => Icons.straighten_rounded,
    };
  }
}

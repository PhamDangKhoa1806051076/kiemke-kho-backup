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

  static const double _wideLayoutMinWidth = 420.0;
  static const double _maxInlineTextScale = 1.15;
  static const WidgetStatePropertyAll<Size> _minSegmentSize =
      WidgetStatePropertyAll<Size>(Size(48, 48));
  static const ButtonStyle _stackedButtonStyle = ButtonStyle(
    tapTargetSize: MaterialTapTargetSize.padded,
    minimumSize: _minSegmentSize,
    padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
      EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    ),
  );
  static const ButtonStyle _inlineButtonStyle = ButtonStyle(
    tapTargetSize: MaterialTapTargetSize.padded,
    minimumSize: _minSegmentSize,
    padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
      EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    ),
  );

  final List<UnitCategory> categories;
  final UnitCategory selected;
  final ValueChanged<UnitCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final double textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final ConverterLocalizer localizer = ConverterLocalizer.of(context);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool useStackedSegments =
            constraints.maxWidth < _wideLayoutMinWidth ||
            textScale > _maxInlineTextScale;

        return SizedBox(
          width: double.infinity,
          child: SegmentedButton<UnitCategory>(
            showSelectedIcon: false,
            style: useStackedSegments
                ? _stackedButtonStyle
                : _inlineButtonStyle,
            segments: categories
                .map(
                  (UnitCategory category) => _buildSegment(
                    category: category,
                    label: localizer.categoryLabel(category),
                    stacked: useStackedSegments,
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
      },
    );
  }

  ButtonSegment<UnitCategory> _buildSegment({
    required UnitCategory category,
    required String label,
    required bool stacked,
  }) {
    final IconData iconData = _iconFor(category);
    if (stacked) {
      return ButtonSegment<UnitCategory>(
        value: category,
        label: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(iconData, size: 18),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              softWrap: true,
              maxLines: 2,
            ),
          ],
        ),
      );
    }

    return ButtonSegment<UnitCategory>(
      value: category,
      icon: Icon(iconData, size: 18),
      label: Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 1,
        softWrap: false,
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

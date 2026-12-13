import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/l10n/generated/app_localizations.dart';
import 'package:stocktaking_app/ui/core/l10n/converter_localizer.dart';

class HistorySection extends StatelessWidget {
  const HistorySection({
    super.key,
    required this.entries,
    required this.onEntryTapped,
    required this.onDeleteAt,
    required this.onClearAll,
  });

  final List<ConversionHistoryEntry> entries;
  final ValueChanged<ConversionHistoryEntry> onEntryTapped;
  final ValueChanged<int> onDeleteAt;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ConverterLocalizer localizer = ConverterLocalizer.of(context);
    final AppLocalizations l10n = localizer.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.recentHistoryHeader,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (entries.isNotEmpty)
              TextButton(
                key: const Key('clear_history_button'),
                onPressed: onClearAll,
                child: Text(l10n.clearAllButton),
              ),
          ],
        ),
        const SizedBox(height: 6),
        if (entries.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.emptyHistoryMessage,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: _buildHistoryItems(
                entries: entries,
                localizer: localizer,
                l10n: l10n,
                dividerColor: colors.outlineVariant.withValues(alpha: 0.6),
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildHistoryItems({
    required List<ConversionHistoryEntry> entries,
    required ConverterLocalizer localizer,
    required AppLocalizations l10n,
    required Color dividerColor,
  }) {
    final List<Widget> children = <Widget>[];
    for (int index = 0; index < entries.length; index++) {
      if (index > 0) {
        children.add(Divider(height: 1, color: dividerColor));
      }
      final ConversionHistoryEntry entry = entries[index];
      final String conversionSummary = localizer.formatHistorySummary(entry);
      children.add(
        ListTile(
          onTap: () => onEntryTapped(entry),
          title: Text(
            conversionSummary,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            '${localizer.categoryLabel(entry.category)} • ${_formatTimestamp(entry.timestamp)}',
          ),
          trailing: IconButton(
            key: Key('delete_history_$index'),
            tooltip: l10n.deleteHistoryItemTooltip(conversionSummary),
            onPressed: () => onDeleteAt(index),
            icon: const Icon(Icons.close_rounded, size: 18),
          ),
        ),
      );
    }
    return children;
  }

  String _formatTimestamp(DateTime timestamp) {
    final String day = timestamp.day.toString().padLeft(2, '0');
    final String month = timestamp.month.toString().padLeft(2, '0');
    final String hour = timestamp.hour.toString().padLeft(2, '0');
    final String minute = timestamp.minute.toString().padLeft(2, '0');
    return '$day/$month $hour:$minute';
  }
}

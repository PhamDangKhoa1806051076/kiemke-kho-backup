import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/services/number_formatter.dart';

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'Lịch sử gần đây',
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
                child: const Text('Xóa tất cả'),
              ),
          ],
        ),
        const SizedBox(height: 6),
        if (entries.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Chưa có lịch sử. Nhấn biểu tượng lưu (hoặc Done trên bàn phím) để lưu phép chuyển đổi.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: entries.length,
              separatorBuilder: (_, _) => Divider(
                height: 1,
                color: colors.outlineVariant.withValues(alpha: 0.6),
              ),
              itemBuilder: (BuildContext context, int index) {
                final ConversionHistoryEntry entry = entries[index];
                final String conversionSummary = _formatConversionSummary(
                  entry,
                );
                return ListTile(
                  onTap: () => onEntryTapped(entry),
                  title: Text(
                    conversionSummary,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${entry.category.label} • ${_formatTimestamp(entry.timestamp)}',
                  ),
                  trailing: IconButton(
                    key: Key('delete_history_$index'),
                    tooltip: 'Xóa mục $conversionSummary',
                    onPressed: () => onDeleteAt(index),
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  String _formatConversionSummary(ConversionHistoryEntry entry) {
    final String inputText =
        '${NumberFormatter.formatExact(entry.inputValue)} ${entry.fromUnit.symbol}';
    final String outputText =
        '${NumberFormatter.format(entry.outputValue)} ${entry.toUnit.symbol}';
    return '$inputText = $outputText';
  }

  String _formatTimestamp(DateTime timestamp) {
    final String day = timestamp.day.toString().padLeft(2, '0');
    final String month = timestamp.month.toString().padLeft(2, '0');
    final String hour = timestamp.hour.toString().padLeft(2, '0');
    final String minute = timestamp.minute.toString().padLeft(2, '0');
    return '$day/$month $hour:$minute';
  }
}

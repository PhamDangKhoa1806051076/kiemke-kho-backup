import 'package:material_ui/material_ui.dart';
import 'package:stocktaking_app/domain/models/conversion_outcome.dart';
import 'package:stocktaking_app/domain/models/unit_category.dart';
import 'package:stocktaking_app/l10n/generated/app_localizations.dart';
import 'package:stocktaking_app/ui/core/l10n/converter_localizer.dart';

class HistorySection extends StatefulWidget {
  const HistorySection({
    super.key,
    required this.entries,
    required this.onEntryTapped,
    required this.onDeleteAt,
    required this.onClearAll,
    this.onTogglePin,
    this.onCopyEntry,
    this.referenceYear,
  });

  final List<ConversionHistoryEntry> entries;
  final ValueChanged<ConversionHistoryEntry> onEntryTapped;
  final ValueChanged<int> onDeleteAt;
  final VoidCallback onClearAll;
  final ValueChanged<int>? onTogglePin;
  final ValueChanged<ConversionHistoryEntry>? onCopyEntry;
  final int? referenceYear;

  @override
  State<HistorySection> createState() => _HistorySectionState();
}

class _HistorySectionState extends State<HistorySection> {
  static const double _minTapTargetExtent = 48.0;
  static const double _inlineActionsMinWidth = 420.0;

  late final TextEditingController _searchController;
  String _searchQuery = '';
  bool _onlyPinned = false;
  UnitCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void didUpdateWidget(covariant HistorySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedCategory != null &&
        !widget.entries.any(
          (ConversionHistoryEntry entry) => entry.category == _selectedCategory,
        )) {
      _selectedCategory = null;
    }
    if (_onlyPinned &&
        !widget.entries.any((ConversionHistoryEntry entry) => entry.isPinned)) {
      _onlyPinned = false;
    }
    if (widget.entries.isEmpty && _searchQuery.isNotEmpty) {
      _searchQuery = '';
      _searchController.clear();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ConverterLocalizer localizer = ConverterLocalizer.of(context);
    final AppLocalizations l10n = localizer.l10n;

    final bool hasPinned = widget.entries.any(
      (ConversionHistoryEntry entry) => entry.isPinned,
    );
    final bool hasUnpinned = widget.entries.any(
      (ConversionHistoryEntry entry) => !entry.isPinned,
    );
    final bool showControls =
        widget.entries.length >= 2 ||
        _searchQuery.isNotEmpty ||
        _onlyPinned ||
        _selectedCategory != null;
    final List<_IndexedHistoryEntry> filteredEntries = _filterEntries(
      localizer: localizer,
    );
    final List<UnitCategory> availableCategories = _availableCategories();
    final int activeYear = widget.referenceYear ?? DateTime.now().year;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                l10n.recentHistoryHeader,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (widget.entries.isNotEmpty)
              TextButton(
                key: const Key('clear_history_button'),
                onPressed: widget.onClearAll,
                child: Text(
                  hasPinned && hasUnpinned
                      ? l10n.clearUnpinnedButton
                      : l10n.clearAllButton,
                ),
              ),
          ],
        ),
        if (showControls) ...<Widget>[
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  key: const Key('history_search_field'),
                  controller: _searchController,
                  onChanged: (String value) {
                    setState(() {
                      _searchQuery = value.trim().toLowerCase();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: l10n.historySearchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            key: const Key('clear_history_search_button'),
                            tooltip: l10n.clearValueTooltip,
                            onPressed: _clearSearch,
                            icon: const Icon(Icons.clear_rounded),
                          ),
                  ),
                ),
              ),
              if (availableCategories.length > 1 || _selectedCategory != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: _CategoryFilterMenuButton(
                    selectedCategory: _selectedCategory,
                    availableCategories: availableCategories,
                    localizer: localizer,
                    onSelected: (UnitCategory? category) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  ),
                ),
            ],
          ),
          if (hasPinned || _selectedCategory != null) ...<Widget>[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                _buildFilterChip(
                  chipKey: const Key('history_filter_all'),
                  label: l10n.historyFilterAll,
                  selected: !_onlyPinned && _selectedCategory == null,
                  colors: colors,
                  onSelected: () {
                    setState(() {
                      _onlyPinned = false;
                      _selectedCategory = null;
                    });
                  },
                ),
                if (hasPinned)
                  _buildFilterChip(
                    chipKey: const Key('history_filter_pinned'),
                    label: l10n.historyFilterPinned,
                    selected: _onlyPinned,
                    colors: colors,
                    onSelected: () {
                      setState(() {
                        _onlyPinned = !_onlyPinned;
                      });
                    },
                  ),
                if (_selectedCategory != null)
                  _buildFilterChip(
                    chipKey: Key('history_filter_${_selectedCategory!.name}'),
                    label: localizer.categoryLabel(_selectedCategory!),
                    selected: true,
                    colors: colors,
                    onSelected: () {
                      setState(() {
                        _selectedCategory = null;
                      });
                    },
                  ),
              ],
            ),
          ],
        ],
        const SizedBox(height: 8),
        if (widget.entries.isEmpty)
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
        else if (filteredEntries.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.emptyFilteredHistoryMessage,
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
                items: filteredEntries,
                localizer: localizer,
                l10n: l10n,
                colors: colors,
                textTheme: textTheme,
                dividerColor: colors.outlineVariant.withValues(alpha: 0.6),
                activeYear: activeYear,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFilterChip({
    required Key chipKey,
    required String label,
    required bool selected,
    required ColorScheme colors,
    required VoidCallback onSelected,
  }) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: _minTapTargetExtent,
        minHeight: _minTapTargetExtent,
      ),
      child: ChoiceChip(
        key: chipKey,
        showCheckmark: false,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        selected: selected,
        selectedColor: colors.secondaryContainer,
        side: BorderSide(
          color: selected ? colors.primary : colors.outline,
          width: selected ? 1.5 : 1.0,
        ),
        label: Text(
          label,
          style: TextStyle(
            color: selected ? colors.onSecondaryContainer : colors.onSurface,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        onSelected: (_) => onSelected(),
      ),
    );
  }

  List<UnitCategory> _availableCategories() {
    final Set<UnitCategory> present = <UnitCategory>{};
    for (final ConversionHistoryEntry entry in widget.entries) {
      present.add(entry.category);
    }
    return present.toList(growable: false);
  }

  List<_IndexedHistoryEntry> _filterEntries({
    required ConverterLocalizer localizer,
  }) {
    final List<_IndexedHistoryEntry> results = <_IndexedHistoryEntry>[];
    for (int index = 0; index < widget.entries.length; index++) {
      final ConversionHistoryEntry entry = widget.entries[index];
      if (_onlyPinned && !entry.isPinned) {
        continue;
      }
      if (_selectedCategory != null && entry.category != _selectedCategory) {
        continue;
      }
      final String summary = localizer.formatHistorySummary(entry);
      if (_searchQuery.isNotEmpty) {
        final String categoryLabel = localizer.categoryLabel(entry.category);
        final bool matches =
            summary.toLowerCase().contains(_searchQuery) ||
            categoryLabel.toLowerCase().contains(_searchQuery);
        if (!matches) {
          continue;
        }
      }
      results.add(
        _IndexedHistoryEntry(index: index, entry: entry, summary: summary),
      );
    }
    return results;
  }

  List<Widget> _buildHistoryItems({
    required List<_IndexedHistoryEntry> items,
    required ConverterLocalizer localizer,
    required AppLocalizations l10n,
    required ColorScheme colors,
    required TextTheme textTheme,
    required Color dividerColor,
    required int activeYear,
  }) {
    final List<Widget> children = <Widget>[];
    for (int i = 0; i < items.length; i++) {
      if (i > 0) {
        children.add(Divider(height: 1, color: dividerColor));
      }
      final _IndexedHistoryEntry item = items[i];
      final ConversionHistoryEntry entry = item.entry;
      final String subtitle =
          '${localizer.categoryLabel(entry.category)} • ${_formatTimestamp(entry.timestamp, activeYear)}';

      children.add(
        _HistoryEntryTile(
          entryIndex: item.index,
          summary: item.summary,
          subtitle: subtitle,
          isPinned: entry.isPinned,
          inlineActionsMinWidth: _inlineActionsMinWidth,
          colors: colors,
          textTheme: textTheme,
          l10n: l10n,
          onTap: () => widget.onEntryTapped(entry),
          onTogglePin: widget.onTogglePin == null
              ? null
              : () => widget.onTogglePin!(item.index),
          onCopy: widget.onCopyEntry == null
              ? null
              : () => widget.onCopyEntry!(entry),
          onDelete: () => widget.onDeleteAt(item.index),
        ),
      );
    }
    return children;
  }

  String _formatTimestamp(DateTime timestamp, int activeYear) {
    final String day = timestamp.day.toString().padLeft(2, '0');
    final String month = timestamp.month.toString().padLeft(2, '0');
    final String hour = timestamp.hour.toString().padLeft(2, '0');
    final String minute = timestamp.minute.toString().padLeft(2, '0');
    if (timestamp.year != activeYear) {
      return '$day/$month/${timestamp.year} $hour:$minute';
    }
    return '$day/$month $hour:$minute';
  }
}

class _CategoryFilterMenuButton extends StatelessWidget {
  const _CategoryFilterMenuButton({
    required this.selectedCategory,
    required this.availableCategories,
    required this.localizer,
    required this.onSelected,
  });

  final UnitCategory? selectedCategory;
  final List<UnitCategory> availableCategories;
  final ConverterLocalizer localizer;
  final ValueChanged<UnitCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final AppLocalizations l10n = localizer.l10n;

    return PopupMenuButton<String>(
      key: const Key('history_category_filter_button'),
      tooltip: l10n.historyFilterAll,
      icon: Icon(
        Icons.filter_list_rounded,
        color: selectedCategory != null
            ? colors.primary
            : colors.onSurfaceVariant,
      ),
      onSelected: (String value) {
        if (value == 'all') {
          onSelected(null);
          return;
        }
        for (final UnitCategory category in availableCategories) {
          if (category.name == value) {
            onSelected(category);
            return;
          }
        }
      },
      itemBuilder: (BuildContext context) {
        return <PopupMenuEntry<String>>[
          PopupMenuItem<String>(
            key: const Key('history_filter_menu_all'),
            value: 'all',
            child: Row(
              children: <Widget>[
                Expanded(child: Text(l10n.historyFilterAll)),
                if (selectedCategory == null)
                  Icon(Icons.check_rounded, size: 18, color: colors.primary),
              ],
            ),
          ),
          for (final UnitCategory category in availableCategories)
            PopupMenuItem<String>(
              key: Key('history_filter_menu_${category.name}'),
              value: category.name,
              child: Row(
                children: <Widget>[
                  Expanded(child: Text(localizer.categoryLabel(category))),
                  if (selectedCategory == category)
                    Icon(Icons.check_rounded, size: 18, color: colors.primary),
                ],
              ),
            ),
        ];
      },
    );
  }
}

final class _IndexedHistoryEntry {
  const _IndexedHistoryEntry({
    required this.index,
    required this.entry,
    required this.summary,
  });

  final int index;
  final ConversionHistoryEntry entry;
  final String summary;
}

class _HistoryEntryTile extends StatelessWidget {
  const _HistoryEntryTile({
    required this.entryIndex,
    required this.summary,
    required this.subtitle,
    required this.isPinned,
    required this.inlineActionsMinWidth,
    required this.colors,
    required this.textTheme,
    required this.l10n,
    required this.onTap,
    required this.onTogglePin,
    required this.onCopy,
    required this.onDelete,
  });

  final int entryIndex;
  final String summary;
  final String subtitle;
  final bool isPinned;
  final double inlineActionsMinWidth;
  final ColorScheme colors;
  final TextTheme textTheme;
  final AppLocalizations l10n;
  final VoidCallback onTap;
  final VoidCallback? onTogglePin;
  final VoidCallback? onCopy;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final Widget details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          summary,
          style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );

    final Widget actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (onTogglePin != null)
          IconButton(
            key: Key('pin_history_$entryIndex'),
            tooltip: isPinned
                ? l10n.unpinHistoryItemTooltip(summary)
                : l10n.pinHistoryItemTooltip(summary),
            onPressed: onTogglePin,
            color: isPinned ? colors.primary : colors.onSurfaceVariant,
            icon: Icon(
              isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
              size: 18,
            ),
          ),
        if (onCopy != null)
          IconButton(
            key: Key('copy_history_$entryIndex'),
            tooltip: l10n.copyHistoryItemTooltip(summary),
            onPressed: onCopy,
            color: colors.onSurfaceVariant,
            icon: const Icon(Icons.copy_rounded, size: 18),
          ),
        IconButton(
          key: Key('delete_history_$entryIndex'),
          tooltip: l10n.deleteHistoryItemTooltip(summary),
          onPressed: onDelete,
          color: colors.onSurfaceVariant,
          icon: const Icon(Icons.close_rounded, size: 18),
        ),
      ],
    );

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            if (constraints.maxWidth >= inlineActionsMinWidth) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(child: details),
                  const SizedBox(width: 8),
                  actions,
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: details,
                ),
                Align(alignment: Alignment.centerRight, child: actions),
              ],
            );
          },
        ),
      ),
    );
  }
}

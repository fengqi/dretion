import 'package:flutter/material.dart';

class FilterBar extends StatelessWidget {
  final String currentFilter;
  final ValueChanged<String> onFilterChanged;

  const FilterBar({
    super.key,
    required this.currentFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        children: [
          _FilterChip(
            label: '全部',
            selected: currentFilter == '' || currentFilter == 'all',
            onTap: () => onFilterChanged('all'),
          ),
          _FilterChip(
            label: '有更新',
            selected: currentFilter == 'outdated',
            onTap: () => onFilterChanged('outdated'),
          ),
          _FilterChip(
            label: '待确认',
            selected: currentFilter == 'untracked',
            onTap: () => onFilterChanged('untracked'),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label, overflow: TextOverflow.visible),
      selected: selected,
      visualDensity: VisualDensity.compact,
      onSelected: (_) => onTap(),
    );
  }
}

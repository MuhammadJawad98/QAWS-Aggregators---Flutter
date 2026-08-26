import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/order_source.dart';

class AggregatorChips extends StatelessWidget {
  const AggregatorChips({
    super.key,
    required this.sources,
    required this.totalCount,
    required this.selected,
    required this.onSelected,
  });

  final List<OrderSource> sources;
  final int totalCount;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    if (sources.isEmpty && totalCount <= 0) return const SizedBox.shrink();

    const chipHeight = 36.0;

    return SizedBox(
      height: chipHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.pageHorizontal,
        ),
        itemCount: sources.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _Chip(
              label: 'All',
              count: totalCount,
              selected: selected == null,
              onTap: () => onSelected(null),
            );
          }
          final source = sources[index - 1];
          return _Chip(
            label: source.name,
            count: source.count,
            selected: selected == source.name,
            onTap: () =>
                onSelected(selected == source.name ? null : source.name),
          );
        },
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = selected ? colors.onAccent : colors.textPrimary;

    return Semantics(
      button: true,
      selected: selected,
      label: '$label, $count orders',
      child: Material(
        color: selected ? colors.accent : colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: Container(
            height: 36,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(
                color: selected ? colors.accent : colors.border,
              ),
            ),
            child: Text(
              '$label ($count)',
              style: context.texts.labelMedium?.copyWith(
                color: foreground,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

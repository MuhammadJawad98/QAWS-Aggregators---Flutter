import 'package:flutter/material.dart';

import '../../features/orders/domain/entities/order_status.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

class StatusStyle {
  const StatusStyle({
    required this.foreground,
    required this.background,
    required this.icon,
  });

  final Color foreground;
  final Color background;
  final IconData icon;

  static StatusStyle of(OrderStatus status, AppPalette colors) {
    switch (status) {
      case OrderStatus.pending:
        return StatusStyle(
          foreground: colors.warning,
          background: colors.warningSurface,
          icon: Icons.schedule_rounded,
        );
      case OrderStatus.submitted:
        return StatusStyle(
          foreground: colors.accent,
          background: colors.accent.withValues(alpha: 0.12),
          icon: Icons.cloud_done_outlined,
        );
    }
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final style = StatusStyle.of(status, context.colors);

    return Semantics(
      label: 'Status ${status.label}',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: style.background,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(style.icon, size: 14, color: style.foreground),
            const SizedBox(width: 4),
            Text(
              status.label,
              style: context.texts.labelMedium?.copyWith(
                color: style.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

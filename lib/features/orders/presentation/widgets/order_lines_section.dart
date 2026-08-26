import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../domain/entities/order_line.dart';
import 'order_line_tile.dart';

class OrderLinesSection extends StatelessWidget {
  const OrderLinesSection({
    super.key,
    required this.lines,
    required this.orderId,
  });

  final List<OrderLine> lines;
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final count = lines.length;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Items', style: context.texts.titleMedium)),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: Text(
                    '$count',
                    style: context.texts.labelMedium?.copyWith(
                      color: colors.accent,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < lines.length; i++) ...[
            FadeSlideIn(
              delay: Duration(milliseconds: 40 * i),
              child: OrderLineTile(
                key: ValueKey('line-$orderId-$i-${lines[i].name}'),
                line: lines[i],
                orderId: orderId,
              ),
            ),
            if (i != lines.length - 1) const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';

class OrderStatsRow extends StatelessWidget {
  const OrderStatsRow({
    super.key,
    required this.shownCount,
    required this.totalCount,
  });

  final int shownCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pageHorizontal,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Semantics(
          label: '$shownCount of $totalCount pending orders',
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$shownCount',
                  style: context.texts.headlineSmall?.copyWith(
                    color: colors.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                TextSpan(
                  text: ' / ',
                  style: context.texts.titleMedium?.copyWith(
                    color: colors.textTertiary,
                  ),
                ),
                TextSpan(
                  text: '$totalCount',
                  style: context.texts.titleMedium?.copyWith(
                    color: colors.textTertiary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

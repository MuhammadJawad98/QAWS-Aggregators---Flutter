import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_states.dart';

class OrderListSkeleton extends StatelessWidget {
  const OrderListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppSpacing.sm,
        AppSpacing.pageHorizontal,
        AppSpacing.xxl,
      ),
      itemCount: 6,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, _) {
        final colors = context.colors;
        return Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadius.borderLg,
            border: Border.all(color: colors.border),
          ),
          child: const Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Row(
                  children: [
                    Skeleton(width: 44, height: 44, radius: 12),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Skeleton(width: 140, height: 16),
                          SizedBox(height: 8),
                          Skeleton(width: 180, height: 12),
                          SizedBox(height: 6),
                          Skeleton(width: 100, height: 10),
                        ],
                      ),
                    ),
                    Skeleton(width: 72, height: 22, radius: 99),
                  ],
                ),
              ),
              Divider(height: 1),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    Skeleton(width: 88, height: 14),
                    Spacer(),
                    Skeleton(width: 110, height: 22, radius: 99),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class HomeHeaderSkeleton extends StatelessWidget {
  const HomeHeaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppSpacing.md,
        AppSpacing.pageHorizontal,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Skeleton(width: 120, height: 12),
          SizedBox(height: AppSpacing.xs),
          Skeleton(width: 180, height: 22),
          SizedBox(height: AppSpacing.sm),
          Skeleton(width: 88, height: 24, radius: 99),
          SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Skeleton(width: 72, height: 32, radius: 99),
              SizedBox(width: 8),
              Skeleton(width: 120, height: 32, radius: 99),
              SizedBox(width: 8),
              Skeleton(width: 96, height: 32, radius: 99),
            ],
          ),
        ],
      ),
    );
  }
}

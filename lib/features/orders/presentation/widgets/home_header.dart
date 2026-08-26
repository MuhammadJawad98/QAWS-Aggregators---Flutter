import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/domain/entities/user.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.user,
    required this.onLogout,
    this.posName,
  });

  final User user;
  final VoidCallback onLogout;
  final String? posName;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final now = DateTime.now();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppSpacing.md,
        AppSpacing.pageHorizontal,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppFormatters.greeting(now),
                  style: context.texts.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.headlineSmall,
                ),
                if (posName != null && posName!.isNotEmpty)
                  Text(
                    posName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.labelSmall?.copyWith(
                      color: colors.accent,
                    ),
                  )
                else
                  Text(
                    AppFormatters.date(now),
                    style: context.texts.labelSmall,
                  ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: 'Sign out',
            child: Material(
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.borderMd,
                side: BorderSide(color: colors.border),
              ),
              child: InkWell(
                onTap: onLogout,
                borderRadius: AppRadius.borderMd,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppConstants.minTouchTarget,
                    minWidth: AppConstants.minTouchTarget,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.logout_rounded,
                          size: 20,
                          color: colors.error,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Sign out',
                          style: context.texts.labelLarge?.copyWith(
                            color: colors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

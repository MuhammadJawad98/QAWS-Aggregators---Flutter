import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

enum AppButtonVariant { primary, secondary, ghost, destructive }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.expanded = true,
    this.icon,
    this.variant = AppButtonVariant.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool expanded;
  final IconData? icon;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null && !loading;

    final Color background;
    final Color foreground;
    final BorderSide side;

    switch (variant) {
      case AppButtonVariant.primary:
        background = enabled ? colors.accent : colors.surfaceMuted;
        foreground = enabled ? colors.onAccent : colors.textTertiary;
        side = BorderSide.none;
      case AppButtonVariant.secondary:
        background = colors.surface;
        foreground = enabled ? colors.textPrimary : colors.textTertiary;
        side = BorderSide(color: colors.border);
      case AppButtonVariant.ghost:
        background = Colors.transparent;
        foreground = enabled ? colors.accent : colors.textTertiary;
        side = BorderSide.none;
      case AppButtonVariant.destructive:
        background = enabled ? colors.error : colors.surfaceMuted;
        foreground = enabled ? colors.onPrimary : colors.textTertiary;
        side = BorderSide.none;
    }

    final child = Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              strokeCap: StrokeCap.round,
              color: foreground,
            ),
          )
        else if (icon != null) ...[
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: AppSpacing.xs),
        ],
        if (loading) const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            loading ? 'Please wait' : label,
            overflow: TextOverflow.ellipsis,
            style: context.texts.labelLarge?.copyWith(color: foreground),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppConstants.minTouchTarget,
        ),
        child: Material(
          color: background,
          borderRadius: AppRadius.borderMd,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: AppRadius.borderMd,
            child: Container(
              width: expanded ? double.infinity : null,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                borderRadius: AppRadius.borderMd,
                border: Border.fromBorderSide(side),
              ),
              alignment: Alignment.center,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/order_line.dart';
import 'remote_image_thumb.dart';

class OrderLineTile extends StatelessWidget {
  const OrderLineTile({
    super.key,
    required this.line,
    this.orderId,
    this.compact = false,
  });

  final OrderLine line;
  final String? orderId;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final thumbSize = compact ? 44.0 : 56.0;

    return Semantics(
      label: '${line.name}, quantity ${line.quantityLabel}',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceMuted.withValues(alpha: 0.72),
          borderRadius: AppRadius.borderMd,
        ),
        child: Padding(
          padding: EdgeInsets.all(compact ? 8 : 10),
          child: Row(
            children: [
              RemoteImageThumb(
                name: line.name,
                url: line.imageUrl,
                size: thumbSize,
                onTap: line.hasImage && orderId != null
                    ? () => context.push(
                        '/orders/$orderId/images/preview',
                        extra: {'path': line.imageUrl, 'title': line.name},
                      )
                    : null,
              ),
              SizedBox(width: compact ? AppSpacing.sm : AppSpacing.md),
              Expanded(
                child: Text(
                  line.name,
                  maxLines: compact ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: compact
                      ? context.texts.titleSmall
                      : context.texts.titleSmall?.copyWith(height: 1.35),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _QuantityChip(label: line.quantityLabel),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuantityChip extends StatelessWidget {
  const _QuantityChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 40, minHeight: 32),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Center(
            child: Text(
              '×$label',
              style: context.texts.labelMedium?.copyWith(color: colors.accent),
            ),
          ),
        ),
      ),
    );
  }
}

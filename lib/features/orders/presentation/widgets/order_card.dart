import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/riyal_amount.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_line.dart';
import 'remote_image_thumb.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final photosReady = order.imagesSubmitted;
    final photoLabel = photosReady
        ? 'Uploaded'
        : '${order.requiredImageCount}–6 photos';
    final semanticLabel =
        '${order.title}, ${order.sourceName}, ${order.status.label}, '
        '${AppFormatters.currency(order.amount)}, $photoLabel';

    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: colors.surface,
        borderRadius: AppRadius.borderLg,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.borderLg,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AppRadius.borderLg,
              border: Border.all(color: colors.border),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SourceAvatar(
                        name: order.sourceName,
                        imageUrl: order.sourceImageUrl,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    order.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.texts.titleLarge,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                StatusBadge(status: order.status),
                              ],
                            ),
                            const SizedBox(height: 4),
                            if (order.subtitle.isNotEmpty)
                              Text(
                                order.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.texts.bodySmall,
                              ),
                            Text(
                              AppFormatters.dateTime(order.createdAt),
                              style: context.texts.bodySmall,
                            ),
                            if (order.lines.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              _LinePreview(lines: order.lines),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: colors.divider),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                  child: Row(
                    children: [
                      Flexible(
                        child: RiyalAmount(
                          value: order.amount,
                          style: context.texts.titleMedium?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _PhotoStatusChip(ready: photosReady, label: photoLabel),
                      Spacer(),
                      ExcludeSemantics(
                        child: Icon(
                          Icons.chevron_right_rounded,
                          color: colors.textTertiary,
                        ),
                      ),
                    ],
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

class _SourceAvatar extends StatelessWidget {
  const _SourceAvatar({required this.name, this.imageUrl});

  final String name;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RemoteImageThumb(
        name: name.isEmpty ? 'AG' : name,
        url: imageUrl,
        size: 44,
      ),
    );
  }
}

class _LinePreview extends StatelessWidget {
  const _LinePreview({required this.lines});

  final List<OrderLine> lines;

  @override
  Widget build(BuildContext context) {
    final shown = lines.take(3).toList();
    final names = lines.map((line) => line.name).join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (shown.any((line) => line.hasImage)) ...[
          SizedBox(
            width: 28 + ((shown.length - 1) * 16),
            height: 28,
            child: Stack(
              children: [
                for (var i = 0; i < shown.length; i++)
                  Positioned(
                    left: i * 16.0,
                    child: RemoteImageThumb(
                      name: shown[i].name,
                      url: shown[i].imageUrl,
                      size: 28,
                      circular: true,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
        ],
        Text(
          names,
          softWrap: true,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: context.texts.labelSmall,
        ),
      ],
    );
  }
}

class _PhotoStatusChip extends StatelessWidget {
  const _PhotoStatusChip({required this.ready, required this.label});

  final bool ready;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = ready ? colors.success : colors.warning;
    final background = ready ? colors.successSurface : colors.warningSurface;

    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            ready ? Icons.check_rounded : Icons.photo_camera_outlined,
            size: 14,
            color: foreground,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: context.texts.labelMedium?.copyWith(
              color: foreground,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

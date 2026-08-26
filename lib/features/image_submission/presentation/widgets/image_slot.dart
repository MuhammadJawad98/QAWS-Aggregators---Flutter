import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_states.dart';
import '../../domain/entities/order_image.dart';

class ImageSlot extends StatelessWidget {
  const ImageSlot({
    super.key,
    required this.image,
    required this.onAdd,
    required this.onPreview,
    required this.onReplace,
    required this.onDelete,
  });

  final OrderImage image;
  final VoidCallback onAdd;
  final VoidCallback onPreview;
  final VoidCallback onReplace;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = 'Image ${image.slotIndex + 1}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.texts.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        AspectRatio(
          aspectRatio: 16 / 10,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: AppRadius.borderLg,
              border: Border.all(
                color: image.status == ImageSlotStatus.failed
                    ? colors.error
                    : colors.border,
              ),
            ),
            child: ClipRRect(
              borderRadius: AppRadius.borderLg,
              child: _content(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _content(BuildContext context) {
    final colors = context.colors;
    switch (image.status) {
      case ImageSlotStatus.empty:
        return InkWell(
          onTap: onAdd,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_a_photo_outlined, color: colors.textTertiary),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Add image',
                  style: context.texts.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      case ImageSlotStatus.capturing:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppSpinner(size: 40, strokeWidth: 3.2),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Processing…',
                style: context.texts.titleSmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        );
      case ImageSlotStatus.failed:
        return InkWell(
          onTap: onAdd,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, color: colors.error),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  image.errorMessage ?? 'Could not add this image',
                  textAlign: TextAlign.center,
                  style: context.texts.bodySmall?.copyWith(color: colors.error),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Tap to try again',
                  style: context.texts.labelMedium?.copyWith(
                    color: colors.accent,
                  ),
                ),
              ],
            ),
          ),
        );
      case ImageSlotStatus.uploaded:
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.file(File(image.path!), fit: BoxFit.cover),
            Positioned(
              right: AppSpacing.xs,
              top: AppSpacing.xs,
              child: Row(
                children: [
                  _MiniAction(
                    icon: Icons.visibility_outlined,
                    tooltip: 'Preview image',
                    onTap: onPreview,
                  ),
                  const SizedBox(width: 4),
                  _MiniAction(
                    icon: Icons.swap_horiz,
                    tooltip: 'Replace image',
                    onTap: onReplace,
                  ),
                  const SizedBox(width: 4),
                  _MiniAction(
                    icon: Icons.delete_outline,
                    tooltip: 'Remove image',
                    onTap: onDelete,
                  ),
                ],
              ),
            ),
          ],
        );
    }
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.overlay,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppConstants.minTouchTarget,
            minHeight: AppConstants.minTouchTarget,
          ),
          child: Icon(icon, size: 18, color: context.colors.onPrimary),
        ),
      ),
    );
  }
}

class ImageSourceSheet extends StatelessWidget {
  const ImageSourceSheet({super.key});

  static Future<ImageSourceChoice?> show(BuildContext context) {
    return showModalBottomSheet<ImageSourceChoice>(
      context: context,
      showDragHandle: true,
      builder: (_) => const ImageSourceSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add image', style: context.texts.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take photo'),
              onTap: () => Navigator.pop(context, ImageSourceChoice.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(context, ImageSourceChoice.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

enum ImageSourceChoice { camera, gallery }

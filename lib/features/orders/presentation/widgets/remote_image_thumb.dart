import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/order_photo.dart';
import 'order_photo_view.dart';

class RemoteImageThumb extends StatelessWidget {
  const RemoteImageThumb({
    super.key,
    required this.name,
    this.url,
    this.size = 56,
    this.radius,
    this.circular = false,
    this.onTap,
  });

  final String name;
  final String? url;
  final double size;
  final double? radius;
  final bool circular;
  final VoidCallback? onTap;

  static final _reconImage = RegExp(r'/api/qaws/recon/image/(\d+)');

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final borderRadius = circular
        ? BorderRadius.circular(size / 2)
        : BorderRadius.circular(radius ?? AppRadius.md);
    final reconId = _reconId;

    Widget image;
    if (reconId != null) {
      image = OrderPhotoView(
        photo: OrderPhoto(id: reconId, filename: name, downloadUrl: url!),
        cacheWidth: (size * 3).round(),
        onTap: onTap,
      );
    } else if (url != null && url!.isNotEmpty) {
      image = Image.network(
        url!,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _Placeholder(name: name, size: size);
        },
        errorBuilder: (_, _, _) => _Placeholder(name: name, size: size),
      );
    } else {
      image = _Placeholder(name: name, size: size);
    }

    final framed = ClipRRect(
      borderRadius: borderRadius,
      child: ColoredBox(
        color: colors.surfaceMuted,
        child: SizedBox(width: size, height: size, child: image),
      ),
    );

    if (onTap == null || reconId != null) return framed;
    return GestureDetector(onTap: onTap, child: framed);
  }

  int? get _reconId {
    final value = url;
    if (value == null || value.isEmpty) return null;
    final match = _reconImage.firstMatch(value);
    if (match == null) return null;
    return int.tryParse(match.group(1)!);
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.name, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ColoredBox(
      color: colors.accent.withValues(alpha: 0.12),
      child: Center(
        child: Text(
          AppFormatters.initials(name),
          style: context.texts.titleSmall?.copyWith(
            color: colors.accent,
            fontSize: size >= 48 ? 16 : 11,
          ),
        ),
      ),
    );
  }
}

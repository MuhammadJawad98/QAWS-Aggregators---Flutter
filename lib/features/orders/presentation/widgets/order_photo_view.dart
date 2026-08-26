import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/order_image_cache.dart';
import '../../domain/entities/order_photo.dart';

class OrderPhotoView extends StatefulWidget {
  const OrderPhotoView({
    super.key,
    required this.photo,
    this.fit = BoxFit.cover,
    this.cacheWidth,
    this.onTap,
  });

  final OrderPhoto photo;
  final BoxFit fit;
  final int? cacheWidth;
  final VoidCallback? onTap;

  @override
  State<OrderPhotoView> createState() => _OrderPhotoViewState();
}

class _OrderPhotoViewState extends State<OrderPhotoView> {
  Uint8List? _bytes;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  void didUpdateWidget(covariant OrderPhotoView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photo.id != widget.photo.id ||
        oldWidget.photo.downloadUrl != widget.photo.downloadUrl) {
      _load();
    }
  }

  Future<void> _load({bool force = false}) async {
    final photo = widget.photo;
    final cache = context.read<OrderImageCache>();
    if (force) cache.evict(photo.id);

    final cached = cache.peek(photo.id);
    setState(() {
      _bytes = cached;
      _loading = cached == null;
    });
    if (cached != null && !force) return;

    try {
      final bytes = await cache.load(photo);
      if (!mounted || widget.photo.id != photo.id) return;
      setState(() {
        _bytes = bytes;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || widget.photo.id != photo.id) return;
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final image = _bytes;

    Widget child;
    if (image != null) {
      child = Image.memory(
        image,
        fit: widget.fit,
        gaplessPlayback: true,
        cacheWidth: widget.cacheWidth,
      );
    } else if (_loading) {
      child = ColoredBox(
        color: colors.surfaceMuted,
        child: const Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    } else {
      child = ColoredBox(
        color: colors.surfaceMuted,
        child: GestureDetector(
          onTap: () => _load(force: true),
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.broken_image_outlined, color: colors.textTertiary),
              const SizedBox(height: 6),
              Text(
                'Tap to retry',
                textAlign: TextAlign.center,
                style: context.texts.labelSmall?.copyWith(
                  color: colors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: image == null ? null : widget.onTap,
      child: Hero(tag: widget.photo.heroTag, child: child),
    );
  }
}

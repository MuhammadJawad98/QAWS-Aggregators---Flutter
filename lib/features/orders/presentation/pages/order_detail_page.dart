import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/state/load_state.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/riyal_amount.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_photo.dart';
import '../providers/order_detail_provider.dart';
import '../providers/orders_provider.dart';
import '../widgets/order_lines_section.dart';
import '../widgets/order_list_skeleton.dart';
import '../widgets/order_photo_view.dart';

class OrderDetailPage extends StatefulWidget {
  const OrderDetailPage({super.key, required this.orderId, this.cached});

  final String orderId;
  final Order? cached;

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cached =
          widget.cached ??
          context.read<OrdersProvider>().orderById(widget.orderId);
      context.read<OrderDetailProvider>().load(widget.orderId, cached: cached);
    });
  }

  @override
  Widget build(BuildContext context) {
    final detail = context.watch<OrderDetailProvider>();
    final title = detail.order?.title ?? AppFormatters.orderId(widget.orderId);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(title),
        actions: [
          if (detail.order != null)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: Center(child: StatusBadge(status: detail.order!.status)),
            ),
        ],
      ),
      body: switch (detail.state) {
        LoadState.initial || LoadState.loading => const OrderListSkeleton(),
        LoadState.error => ErrorState(
          message: detail.errorMessage ?? "We couldn't load this order.",
          onRetry: () => detail.load(
            widget.orderId,
            cached: context.read<OrdersProvider>().orderById(widget.orderId),
          ),
        ),
        LoadState.success => _OrderDetailBody(
          order: detail.order!,
          onSubmitImages: () async {
            final submitted = await context.push<bool>(
              '/orders/${widget.orderId}/images',
            );
            if (submitted == true && context.mounted) {
              context.read<OrdersProvider>().removeOrder(widget.orderId);
              context.go('/home');
            }
          },
        ),
      },
    );
  }
}

class _OrderDetailBody extends StatelessWidget {
  const _OrderDetailBody({required this.order, required this.onSubmitImages});

  final Order order;
  final VoidCallback onSubmitImages;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              AppSpacing.sm,
              AppSpacing.pageHorizontal,
              AppSpacing.xxl,
            ),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.title, style: context.texts.titleLarge),
                    if (order.sourceName.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        order.sourceName,
                        style: context.texts.titleSmall?.copyWith(
                          color: context.colors.accent,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    _MetaRow(
                      label: 'Order ID',
                      value: AppFormatters.orderId(order.id),
                    ),
                    _MetaRow(
                      label: 'Receipt',
                      value: order.receiptNumber.isEmpty
                          ? '—'
                          : order.receiptNumber,
                    ),
                    _MetaRow(
                      label: 'Date',
                      value: AppFormatters.dateTime(order.createdAt),
                    ),
                    _MetaRow(label: 'Status', value: order.status.label),
                    _MetaRow(
                      label: 'Amount',
                      child: RiyalAmount(
                        value: order.amount,
                        style: context.texts.bodyMedium,
                      ),
                    ),
                    if (order.branch != null)
                      _MetaRow(label: 'Branch', value: order.branch!),
                    _MetaRow(
                      label: 'Photos',
                      value: '${order.imageCount}',
                      last: order.lines.isEmpty,
                    ),
                  ],
                ),
              ),
              if (order.lines.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                OrderLinesSection(lines: order.lines, orderId: order.id),
              ],
              if (order.images.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Submitted photos',
                        style: context.texts.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          for (final photo in order.images)
                            _PhotoThumb(
                              photo: photo,
                              onTap: () {
                                context.push(
                                  '/orders/${order.id}/images/preview',
                                  extra: photo,
                                );
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              AppSpacing.sm,
              AppSpacing.pageHorizontal,
              AppSpacing.md,
            ),
            child: order.canSubmitImages
                ? AppButton(
                    label: 'Upload order images',
                    onPressed: onSubmitImages,
                    icon: Icons.photo_camera_outlined,
                  )
                : AppButton(
                    label: 'Images already submitted',
                    onPressed: null,
                    icon: Icons.check,
                  ),
          ),
        ),
      ],
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({required this.photo, required this.onTap});

  final OrderPhoto photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: photo.filename,
      child: ClipRRect(
        borderRadius: AppRadius.borderMd,
        child: SizedBox(
          width: 96,
          height: 96,
          child: OrderPhotoView(photo: photo, cacheWidth: 256, onTap: onTap),
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.label,
    this.value,
    this.child,
    this.last = false,
  });

  final String label;
  final String? value;
  final Widget? child;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: context.texts.bodySmall?.copyWith(
                color: context.colors.textTertiary,
              ),
            ),
          ),
          Expanded(
            child: child ?? Text(value ?? '', style: context.texts.bodyMedium),
          ),
        ],
      ),
    );
  }
}

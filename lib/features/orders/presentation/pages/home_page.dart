import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/state/load_state.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../pos/presentation/providers/pos_provider.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_status.dart';
import '../providers/orders_provider.dart';
import '../widgets/aggregator_chips.dart';
import '../widgets/home_header.dart';
import '../widgets/order_card.dart';
import '../widgets/order_list_skeleton.dart';
import '../widgets/order_stats.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final pos = context.read<PosProvider>();
    if (!pos.hasSelection) {
      context.go('/pos');
      return;
    }
    await context.read<OrdersProvider>().load(pos.selected!.sessionId!);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmLogout() async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Sign out?',
      message: 'You will need to sign in again to manage orders.',
      confirmLabel: 'Sign out',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final orders = context.read<OrdersProvider>();
    final pos = context.read<PosProvider>();
    final auth = context.read<AuthProvider>();
    orders.clear();
    await pos.clear();
    await auth.logout();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final orders = context.watch<OrdersProvider>();
    final pos = context.watch<PosProvider>();
    final online = context.watch<ConnectivityService>().isOnline;
    final user = auth.user;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.orderLookup),
        backgroundColor: context.colors.accent,
        foregroundColor: context.colors.onAccent,
        icon: const Icon(Icons.search),
        label: const Text('Look up order'),
      ),
      body: Column(
        children: [
          if (!online) const OfflineBanner(),
          Expanded(
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  if (user != null)
                    HomeHeader(
                      user: user,
                      posName: pos.selected?.configName,
                      onLogout: _confirmLogout,
                    ),
                  if (orders.state == LoadState.loading &&
                      orders.allOrders.isEmpty)
                    const HomeHeaderSkeleton()
                  else if (orders.state == LoadState.success) ...[
                    // OrderStatsRow(opt
                    //   shownCount: orders.displayedOrders.length,
                    //   totalCount: orders.totalCount,
                    // ),
                    const SizedBox(height: AppSpacing.sm),
                    AggregatorChips(
                      sources: orders.sources,
                      totalCount: orders.totalCount,
                      selected: orders.query.sourceName,
                      onSelected: orders.setSource,
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageHorizontal,
                      AppSpacing.sm,
                      AppSpacing.pageHorizontal,
                      AppSpacing.md,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: AppSearchBar(
                            controller: _searchController,
                            hint: 'Search display ID, source, receipt…',
                            onChanged: orders.setSearch,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        _SortMenu(orders: orders),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _OrdersBody(
                      orders: orders,
                      sessionId: pos.selected?.sessionId,
                      onResetFilters: () {
                        _searchController.clear();
                        orders.resetFilters();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SortMenu extends StatelessWidget {
  const _SortMenu({required this.orders});

  final OrdersProvider orders;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return PopupMenuButton<OrderSort>(
      tooltip: 'Sort orders',
      initialValue: orders.query.sort,
      onSelected: orders.setSort,
      offset: const Offset(0, 48),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
      itemBuilder: (context) => [
        for (final sort in OrderSort.values)
          CheckedPopupMenuItem(
            value: sort,
            checked: orders.query.sort == sort,
            child: Text(sort.label),
          ),
      ],
      child: _ToolbarButton(
        icon: Icons.swap_vert_rounded,
        tooltip: 'Sort orders',
        foreground: colors.textPrimary,
        background: colors.surface,
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({
    required this.icon,
    required this.tooltip,
    required this.foreground,
    required this.background,
    this.active = false,
    this.badge = false,
    this.label,
  });

  final IconData icon;
  final String tooltip;
  final Color foreground;
  final Color background;
  final bool active;
  final bool badge;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedContainer(
      duration: context.animFast,
      curve: Curves.easeOutCubic,
      constraints: const BoxConstraints(
        minWidth: AppConstants.minTouchTarget,
        minHeight: AppConstants.minTouchTarget,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: label == null ? 0 : AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.borderMd,
        border: Border.all(color: active ? colors.accent : colors.border),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(icon, color: foreground, size: 22),
              if (badge)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colors.onAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.accent, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
          if (label != null) ...[
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 88),
              child: Text(
                label!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.texts.labelMedium?.copyWith(color: foreground),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OrdersBody extends StatelessWidget {
  const _OrdersBody({
    required this.orders,
    required this.onResetFilters,
    this.sessionId,
  });

  final OrdersProvider orders;
  final VoidCallback onResetFilters;
  final int? sessionId;

  @override
  Widget build(BuildContext context) {
    switch (orders.state) {
      case LoadState.initial:
      case LoadState.loading:
        return const OrderListSkeleton();
      case LoadState.error:
        return ErrorState(
          message: orders.errorMessage ?? "We couldn't load your orders.",
          onRetry: sessionId == null ? null : () => orders.load(sessionId!),
        );
      case LoadState.success:
        if (orders.allOrders.isEmpty) {
          return EmptyState(
            title: 'No pending photos',
            message:
                'Aggregator orders that still need photos will appear here.',
            onAction: sessionId == null
                ? null
                : () => orders.load(sessionId!, refresh: true),
            actionLabel: 'Refresh',
          );
        }
        final visible = orders.displayedOrders;
        if (visible.isEmpty) {
          return EmptyState(
            icon: Icons.search_off,
            title: 'No matching orders',
            message: 'Try a different display ID, source, or receipt number.',
            actionLabel: 'Reset filters',
            onAction: onResetFilters,
          );
        }
        return RefreshIndicator(
          color: context.colors.accent,
          onRefresh: () => orders.load(sessionId!, refresh: true),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              AppSpacing.xs,
              AppSpacing.pageHorizontal,
              96,
            ),
            itemCount: visible.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final order = visible[index];
              return _AnimatedOrderCard(order: order, index: index);
            },
          ),
        );
    }
  }
}

class _AnimatedOrderCard extends StatelessWidget {
  const _AnimatedOrderCard({required this.order, required this.index});

  final Order order;
  final int index;

  @override
  Widget build(BuildContext context) {
    final duration = context.reduceMotion
        ? Duration.zero
        : Duration(milliseconds: 280 + (index.clamp(0, 8) * 55));

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - value)),
            child: Transform.scale(
              scale: 0.97 + (0.03 * value),
              alignment: Alignment.topCenter,
              child: child,
            ),
          ),
        );
      },
      child: OrderCard(
        order: order,
        onTap: () => context.push('/orders/${order.id}'),
      ),
    );
  }
}

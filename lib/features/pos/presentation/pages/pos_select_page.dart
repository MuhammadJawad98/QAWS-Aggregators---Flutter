import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/state/load_state.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../orders/presentation/providers/orders_provider.dart';
import '../../domain/entities/pos_config.dart';
import '../providers/pos_provider.dart';

class PosSelectPage extends StatefulWidget {
  const PosSelectPage({super.key, this.switching = false});

  final bool switching;

  @override
  State<PosSelectPage> createState() => _PosSelectPageState();
}

class _PosSelectPageState extends State<PosSelectPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final pos = context.read<PosProvider>();
    await pos.load();
    if (!mounted) return;
    if (!widget.switching && pos.hasSelection) {
      context.go('/home');
    }
  }

  Future<void> _choose(PosConfig config) async {
    if (!config.hasOpenSession) return;
    await context.read<PosProvider>().select(config);
    if (!mounted) return;
    context.read<OrdersProvider>().clear();
    context.go('/home');
  }

  Future<void> _logout() async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Sign out?',
      message: 'You will need to sign in again to continue.',
      confirmLabel: 'Sign out',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final pos = context.read<PosProvider>();
    final orders = context.read<OrdersProvider>();
    final auth = context.read<AuthProvider>();
    await pos.clear();
    orders.clear();
    await auth.logout();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.switching ? 'Switch POS' : 'Select POS'),
        leading: widget.switching
            ? IconButton(
                tooltip: 'Back',
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: switch (pos.state) {
        LoadState.initial || LoadState.loading => const AppLoader(
          title: 'Loading POS…',
          label: 'Checking open sessions',
        ),
        LoadState.error => ErrorState(
          message: pos.errorMessage ?? "We couldn't load POS registers.",
          onRetry: () => pos.load(),
        ),
        LoadState.success => _PosBody(
          userName: user?.name,
          configs: pos.configs,
          selectedId: pos.selected?.configId,
          onRefresh: () => pos.load(),
          onChoose: _choose,
        ),
      },
    );
  }
}

class _PosBody extends StatelessWidget {
  const _PosBody({
    required this.userName,
    required this.configs,
    required this.selectedId,
    required this.onRefresh,
    required this.onChoose,
  });

  final String? userName;
  final List<PosConfig> configs;
  final int? selectedId;
  final Future<void> Function() onRefresh;
  final Future<void> Function(PosConfig config) onChoose;

  @override
  Widget build(BuildContext context) {
    if (configs.isEmpty) {
      return EmptyState(
        icon: Icons.point_of_sale_outlined,
        title: 'No POS found',
        message: 'No registers are assigned to this user.',
        actionLabel: 'Refresh',
        onAction: onRefresh,
      );
    }

    final open = configs.where((item) => item.hasOpenSession).toList();
    if (open.isEmpty) {
      return EmptyState(
        icon: Icons.lock_clock_outlined,
        title: 'No open session',
        message: 'Open a POS session in the Point of Sale app, then refresh this list.',
        actionLabel: 'Refresh',
        onAction: onRefresh,
      );
    }

    return RefreshIndicator(
      color: context.colors.accent,
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppSpacing.sm,
          AppSpacing.pageHorizontal,
          AppSpacing.xxl,
        ),
        children: [
          FadeSlideIn(
            child: Text(
              userName == null
                  ? 'Choose a register with an open session.'
                  : 'Hi $userName, choose a register with an open session.',
              style: context.texts.bodyMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          for (var i = 0; i < configs.length; i++) ...[
            FadeSlideIn(
              delay: Duration(milliseconds: 40 * i),
              child: _PosTile(
                config: configs[i],
                selected: configs[i].configId == selectedId,
                onTap: configs[i].hasOpenSession
                    ? () => onChoose(configs[i])
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _PosTile extends StatelessWidget {
  const _PosTile({
    required this.config,
    required this.selected,
    required this.onTap,
  });

  final PosConfig config;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final open = config.hasOpenSession;
    return Material(
      color: colors.surface,
      borderRadius: AppRadius.borderLg,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderLg,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.borderLg,
            border: Border.all(
              color: selected ? colors.accent : colors.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: (open ? colors.accent : colors.textTertiary)
                        .withValues(alpha: 0.12),
                    borderRadius: AppRadius.borderMd,
                  ),
                  child: Icon(
                    Icons.point_of_sale_rounded,
                    color: open ? colors.accent : colors.textTertiary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(config.configName, style: context.texts.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        open
                            ? 'Session open${config.sessionState == null ? '' : ' · ${config.sessionState}'}'
                            : 'No open session',
                        style: context.texts.bodySmall?.copyWith(
                          color: open ? colors.success : colors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (open)
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.chevron_right_rounded,
                    color: selected ? colors.accent : colors.textTertiary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

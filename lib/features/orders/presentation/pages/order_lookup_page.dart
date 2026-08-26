import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/repositories/order_repository.dart';

class OrderLookupPage extends StatefulWidget {
  const OrderLookupPage({super.key});

  @override
  State<OrderLookupPage> createState() => _OrderLookupPageState();
}

class _OrderLookupPageState extends State<OrderLookupPage> {
  final _formKey = GlobalKey<FormState>();
  final _orderIdController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _orderIdController.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    try {
      final id = _orderIdController.text.trim();
      final order = await context.read<OrderRepository>().getOrder(id);
      if (!mounted) return;
      await context.push('/orders/${order.id}', extra: order);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = ErrorMapper.userMessage(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Look up order'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              AppSpacing.md,
              AppSpacing.pageHorizontal,
              AppSpacing.xxl,
            ),
            children: [
              Text(
                'Enter the order ID from the aggregator or POS ticket to load its details.',
                style: context.texts.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppTextField(
                controller: _orderIdController,
                label: 'Order ID',
                hint: 'e.g. 875503',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                prefixIcon: Icons.tag,
                autocorrect: false,
                enabled: !_loading,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: Validators.orderId,
                onSubmitted: (_) {
                  if (!_loading) _fetch();
                },
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                _ErrorBanner(message: _error!),
              ],
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Fetch details',
                loading: _loading,
                onPressed: _loading ? null : _fetch,
                icon: Icons.search,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.errorSurface,
        borderRadius: AppRadius.borderMd,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: colors.error, size: 18),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: context.texts.bodySmall?.copyWith(color: colors.error),
            ),
          ),
        ],
      ),
    );
  }
}

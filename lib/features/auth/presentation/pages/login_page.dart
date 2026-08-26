import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../providers/auth_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _rememberMe = true;
  bool _prefilled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_prefilled) return;
    final auth = context.read<AuthProvider>();
    final rememberedUser = auth.rememberedEmail;
    final rememberedPassword = auth.rememberedPassword;
    if (rememberedUser != null && rememberedUser.isNotEmpty) {
      _emailController.text = rememberedUser;
      _rememberMe = true;
    }
    if (rememberedPassword != null && rememberedPassword.isNotEmpty) {
      _passwordController.text = rememberedPassword;
      _rememberMe = true;
    }
    _prefilled = true;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    auth.clearError();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final success = await auth.login(
      email: _emailController.text,
      password: _passwordController.text,
      rememberMe: _rememberMe,
    );
    if (!mounted) return;
    if (success) context.go('/pos');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final auth = context.watch<AuthProvider>();
    final loading = auth.isAuthenticating;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageHorizontal,
                vertical: AppSpacing.xl,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 48,
                ),
                child: AutofillGroup(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppSpacing.lg),
                        const FadeSlideIn(child: AppLogo(size: 64)),
                        const SizedBox(height: AppSpacing.xl),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 80),
                          child: Text(
                            'Welcome back',
                            style: context.texts.headlineLarge,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 140),
                          child: Text(
                            'Sign in with your POS username to collect aggregator order photos.',
                            style: context.texts.bodyMedium?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 200),
                          child: Column(
                            children: [
                              AppTextField(
                                controller: _emailController,
                                label: 'Username',
                                hint: 'POS username or email',
                                keyboardType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                                prefixIcon: Icons.person_outline,
                                autofillHints: const [
                                  AutofillHints.username,
                                  AutofillHints.email,
                                ],
                                autocorrect: false,
                                validator: Validators.username,
                                enabled: !loading,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppTextField(
                                controller: _passwordController,
                                label: 'Password',
                                hint: 'Enter your password',
                                obscureText: _obscure,
                                textInputAction: TextInputAction.done,
                                prefixIcon: Icons.lock_outline,
                                autofillHints: const [AutofillHints.password],
                                autocorrect: false,
                                validator: Validators.password,
                                enabled: !loading,
                                onSubmitted: (_) => _submit(),
                                suffix: PasswordSuffix(
                                  visible: !_obscure,
                                  onToggle: () =>
                                      setState(() => _obscure = !_obscure),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            SizedBox(
                              width: AppConstants.minTouchTarget,
                              height: AppConstants.minTouchTarget,
                              child: Checkbox(
                                value: _rememberMe,
                                onChanged: loading
                                    ? null
                                    : (value) => setState(
                                        () => _rememberMe = value ?? false,
                                      ),
                              ),
                            ),
                            Text(
                              'Remember me',
                              style: context.texts.bodyMedium,
                            ),
                          ],
                        ),
                        if (auth.errorMessage != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          _ErrorBanner(message: auth.errorMessage!),
                        ],
                        const SizedBox(height: AppSpacing.xl),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 280),
                          child: AppButton(
                            label: 'Sign in',
                            loading: loading,
                            onPressed: loading ? null : _submit,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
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

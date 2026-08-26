import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../pos/presentation/providers/pos_provider.dart';
import '../providers/auth_provider.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _nameFade;
  late final Animation<Offset> _nameSlide;
  late final Animation<double> _tagFade;
  late final Animation<double> _loaderFade;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _logoFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0, 0.42, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.78, end: 1).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0, 0.5, curve: Curves.easeOutCubic),
      ),
    );
    _nameFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.28, 0.64, curve: Curves.easeOut),
    );
    _nameSlide = Tween<Offset>(begin: const Offset(0, 0.22), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _intro,
            curve: const Interval(0.28, 0.64, curve: Curves.easeOutCubic),
          ),
        );
    _tagFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.46, 0.82, curve: Curves.easeOut),
    );
    _loaderFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.64, 1, curve: Curves.easeOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.reduceMotion) {
        _intro.value = 1;
      } else {
        _intro.forward();
      }
      _bootstrap();
    });
  }

  Future<void> _bootstrap() async {
    final auth = context.read<AuthProvider>();
    final started = DateTime.now();
    await auth.initialize();
    final elapsed = DateTime.now().difference(started);
    if (elapsed < AppConstants.splashMinDuration) {
      await Future<void>.delayed(AppConstants.splashMinDuration - elapsed);
    }
    if (!mounted) return;
    if (auth.isAuthenticated) {
      final pos = context.read<PosProvider>();
      await pos.load();
      if (!mounted) return;
      context.go(pos.hasSelection ? '/home' : '/pos');
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.background,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.12),
            radius: 0.9,
            colors: [
              colors.accent.withValues(alpha: 0.1),
              colors.background,
            ],
          ),
        ),
        child: SafeArea(
          child: Semantics(
            label: 'Loading ${AppConstants.appName}',
            child: Center(
              child: AnimatedBuilder(
                animation: _intro,
                builder: (context, _) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FadeTransition(
                        opacity: _logoFade,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: const AppLogo(size: 120),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      FadeTransition(
                        opacity: _nameFade,
                        child: SlideTransition(
                          position: _nameSlide,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xl,
                            ),
                            child: Text(
                              AppConstants.appName,
                              textAlign: TextAlign.center,
                              style: context.texts.displaySmall,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      FadeTransition(
                        opacity: _tagFade,
                        child: Text(
                          AppConstants.appTagline,
                          textAlign: TextAlign.center,
                          style: context.texts.bodyMedium?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      FadeTransition(
                        opacity: _loaderFade,
                        child: CupertinoActivityIndicator(
                          radius: 14,
                          color: colors.accent,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

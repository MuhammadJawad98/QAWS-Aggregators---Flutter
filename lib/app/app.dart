import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/routing/app_router.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import 'providers.dart';

class QawsApp extends StatefulWidget {
  const QawsApp({super.key});

  @override
  State<QawsApp> createState() => _QawsAppState();
}

class _QawsAppState extends State<QawsApp> {
  GoRouter? _router;

  @override
  Widget build(BuildContext context) {
    return AppBindings(
      child: Builder(
        builder: (context) {
          _router ??= createRouter(context.read<AuthProvider>());
          return MaterialApp.router(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            routerConfig: _router,
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/networking/api_client.dart';
import '../core/services/connectivity_service.dart';
import '../core/services/image_service.dart';
import '../core/services/permission_service.dart';
import '../core/services/session_service.dart';
import '../features/auth/data/datasources/auth_remote_datasource.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/image_submission/data/datasources/image_remote_datasource.dart';
import '../features/image_submission/data/repositories/image_repository_impl.dart';
import '../features/image_submission/domain/repositories/image_repository.dart';
import '../features/orders/data/datasources/order_remote_datasource.dart';
import '../features/orders/data/order_image_cache.dart';
import '../features/orders/data/repositories/order_repository_impl.dart';
import '../features/orders/domain/repositories/order_repository.dart';
import '../features/orders/presentation/providers/orders_provider.dart';
import '../features/pos/data/datasources/pos_remote_datasource.dart';
import '../features/pos/data/repositories/pos_repository_impl.dart';
import '../features/pos/domain/repositories/pos_repository.dart';
import '../features/pos/presentation/providers/pos_provider.dart';

class AppBindings extends StatelessWidget {
  const AppBindings({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => ApiClient()),
        ChangeNotifierProvider(create: (_) => ConnectivityService()..start()),
        Provider(create: (_) => SessionService()),
        Provider(create: (_) => const ImageService()),
        Provider(create: (_) => const PermissionService()),
        Provider(
          create: (context) => AuthRemoteDataSource(context.read<ApiClient>()),
        ),
        Provider(
          create: (context) => PosRemoteDataSource(context.read<ApiClient>()),
        ),
        Provider(
          create: (context) => OrderRemoteDataSource(context.read<ApiClient>()),
        ),
        Provider(
          create: (context) => ImageRemoteDataSource(context.read<ApiClient>()),
        ),
        Provider<AuthRepository>(
          create: (context) => AuthRepositoryImpl(
            context.read<AuthRemoteDataSource>(),
            context.read<SessionService>(),
          ),
        ),
        Provider<PosRepository>(
          create: (context) =>
              PosRepositoryImpl(context.read<PosRemoteDataSource>()),
        ),
        Provider<OrderRepository>(
          create: (context) =>
              OrderRepositoryImpl(context.read<OrderRemoteDataSource>()),
        ),
        Provider(
          create: (context) => OrderImageCache(context.read<OrderRepository>()),
        ),
        Provider<ImageRepository>(
          create: (context) => ImageRepositoryImpl(
            context.read<ImageRemoteDataSource>(),
            context.read<ConnectivityService>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => AuthProvider(context.read<AuthRepository>()),
        ),
        ChangeNotifierProxyProvider<AuthProvider, PosProvider>(
          create: (context) => PosProvider(
            context.read<PosRepository>(),
            context.read<SessionService>(),
            auth: context.read<AuthProvider>(),
          ),
          update: (context, auth, previous) =>
              previous ??
              PosProvider(
                context.read<PosRepository>(),
                context.read<SessionService>(),
                auth: auth,
              ),
        ),
        ChangeNotifierProvider(
          create: (context) => OrdersProvider(context.read<OrderRepository>()),
        ),
      ],
      child: child,
    );
  }
}

import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/image_submission/presentation/pages/image_preview_page.dart';
import '../../features/image_submission/presentation/pages/image_submission_page.dart';
import '../../features/image_submission/presentation/providers/image_submission_provider.dart';
import '../../features/orders/domain/entities/order_photo.dart';
import '../../features/orders/domain/entities/order.dart';
import '../../features/orders/presentation/pages/home_page.dart';
import '../../features/orders/presentation/pages/order_detail_page.dart';
import '../../features/orders/presentation/pages/order_lookup_page.dart';
import '../../features/orders/presentation/pages/order_photo_preview_page.dart';
import '../../features/orders/presentation/providers/order_detail_provider.dart';
import '../../features/pos/presentation/pages/pos_select_page.dart';

class AppRoutes {
  AppRoutes._();

  static const splash = '/splash';
  static const login = '/login';
  static const pos = '/pos';
  static const home = '/home';
  static const orderLookup = '/orders/lookup';
}

GoRouter createRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: auth,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final loggingIn = location == AppRoutes.login;
      final splashing = location == AppRoutes.splash;

      if (auth.isInitializing && !splashing) return AppRoutes.splash;
      if (!auth.isInitializing &&
          !auth.isAuthenticated &&
          !loggingIn &&
          !splashing) {
        return AppRoutes.login;
      }
      if (auth.isAuthenticated && loggingIn) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.pos,
        builder: (context, state) {
          final switching = state.uri.queryParameters['switch'] == '1';
          return PosSelectPage(switching: switching);
        },
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: AppRoutes.orderLookup,
        builder: (context, state) => const OrderLookupPage(),
      ),
      GoRoute(
        path: '/orders/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final extra = state.extra;
          return ChangeNotifierProvider(
            create: (context) => OrderDetailProvider(context.read()),
            child: OrderDetailPage(
              orderId: id,
              cached: extra is Order ? extra : null,
            ),
          );
        },
      ),
      GoRoute(
        path: '/orders/:id/images',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ChangeNotifierProvider(
            create: (context) => ImageSubmissionProvider(
              context.read(),
              context.read(),
              context.read(),
              userId: context.read<AuthProvider>().user?.userId ?? 0,
            ),
            child: ImageSubmissionPage(orderId: id),
          );
        },
      ),
      GoRoute(
        path: '/orders/:id/images/preview',
        builder: (context, state) {
          final extra = state.extra;
          if (extra is OrderPhoto) {
            return OrderPhotoPreviewPage(photo: extra);
          }
          final map = extra as Map<String, dynamic>? ?? {};
          return ImagePreviewPage(
            path: map['path'] as String? ?? '',
            title: map['title'] as String? ?? 'Preview',
          );
        },
      ),
      GoRoute(
        path: '/orders/:id/success',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return SubmissionSuccessPage(
            orderId: id,
            imageCount: extra['count'] as int? ?? 3,
          );
        },
      ),
    ],
  );
}

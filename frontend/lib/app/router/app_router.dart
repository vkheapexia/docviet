import 'package:docviet_frontend/app/router/route_guards.dart';
import 'package:docviet_frontend/app/router/route_paths.dart';
import 'package:docviet_frontend/app/router/skeleton_pages.dart';
import 'package:docviet_frontend/core/auth/session_controller.dart';
import 'package:docviet_frontend/core/config/app_config_providers.dart';
import 'package:docviet_frontend/core/widgets/app_shell_scaffold.dart';
import 'package:docviet_frontend/features/auth/presentation/pages/auth_callback_page.dart';
import 'package:docviet_frontend/features/auth/presentation/pages/login_page.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

/// Application [GoRouter] configured with role and feature-flag guards.
///
/// Uses a [ChangeNotifier] bridge so session or flag transitions trigger
/// `redirect` re-evaluation without recreating the router instance.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final refreshListenable = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshListenable.dispose);

  final router = GoRouter(
    initialLocation: RoutePaths.home,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      return RouteGuards.evaluate(
        uri: state.uri,
        session: ref.read(sessionControllerProvider),
        features: ref.read(featureFlagsProvider),
      );
    },
    routes: <RouteBase>[
      GoRoute(
        path: RoutePaths.login,
        pageBuilder: (context, state) => NoTransitionPage<void>(
          child: LoginPage(
            fromPath: state.uri.queryParameters['from'],
            errorCode: state.uri.queryParameters['error'],
          ),
        ),
      ),
      GoRoute(
        path: RoutePaths.authCallback,
        pageBuilder: (context, state) => NoTransitionPage<void>(
          child: AuthCallbackPage(
            returnTo: state.uri.queryParameters['returnTo'],
          ),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AppShellScaffold(currentPath: state.uri.path, child: child),
        routes: <RouteBase>[
          GoRoute(
            path: RoutePaths.home,
            builder: (context, state) => const HomeSkeletonPage(),
          ),
          GoRoute(
            path: RoutePaths.stories,
            builder: (context, state) => const StoriesSkeletonPage(),
          ),
          GoRoute(
            path: RoutePaths.profile,
            builder: (context, state) => const ProfileSkeletonPage(),
          ),
          GoRoute(
            path: RoutePaths.studio,
            builder: (context, state) => const StudioSkeletonPage(),
          ),
          GoRoute(
            path: RoutePaths.admin,
            builder: (context, state) => const AdminSkeletonPage(),
          ),
          GoRoute(
            path: RoutePaths.comingSoon,
            builder: (context, state) => const ComingSoonSkeletonPage(),
          ),
          GoRoute(
            path: RoutePaths.vip,
            builder: (context, state) => const ComingSoonSkeletonPage(),
          ),
          GoRoute(
            path: RoutePaths.creatorPackage,
            builder: (context, state) => const ComingSoonSkeletonPage(),
          ),
          GoRoute(
            path: RoutePaths.live,
            builder: (context, state) => const ComingSoonSkeletonPage(),
          ),
          GoRoute(
            path: RoutePaths.store,
            builder: (context, state) => const ComingSoonSkeletonPage(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => AppShellScaffold(
      currentPath: state.uri.path,
      child: const NotFoundSkeletonPage(),
    ),
  );

  ref.onDispose(router.dispose);
  return router;
}

final class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref
      ..listen(sessionControllerProvider, (_, _) => notifyListeners())
      ..listen(featureFlagsProvider, (_, _) => notifyListeners());
  }
}

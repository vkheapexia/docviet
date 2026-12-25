import 'package:docviet_frontend/app/app.dart';
import 'package:docviet_frontend/app/router/app_router.dart';
import 'package:docviet_frontend/app/router/route_paths.dart';
import 'package:docviet_frontend/app/router/skeleton_pages.dart';
import 'package:docviet_frontend/core/auth/auth_role.dart';
import 'package:docviet_frontend/core/auth/session_controller.dart';
import 'package:docviet_frontend/features/auth/presentation/pages/login_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('appRouterProvider integration', () {
    testWidgets(
      'redirects Guest from /profile to /login and resumes after sign-in',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const DocVietApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(HomeSkeletonPage), findsOneWidget);

        container.read(appRouterProvider).go(RoutePaths.profile);
        await tester.pumpAndSettle();

        expect(find.byType(LoginPage), findsOneWidget);

        container
            .read(sessionControllerProvider.notifier)
            .signIn(
              userId: 'reader-1',
              displayName: 'Test Reader',
              role: AuthRole.reader,
            );
        await tester.pumpAndSettle();

        expect(find.byType(ProfileSkeletonPage), findsOneWidget);
      },
    );

    testWidgets(
      'blocks Reader from /studio and allows Creator after role change',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const DocVietApp(),
          ),
        );
        await tester.pumpAndSettle();

        container
            .read(sessionControllerProvider.notifier)
            .signIn(
              userId: 'reader-1',
              displayName: 'Test Reader',
              role: AuthRole.reader,
            );
        container.read(appRouterProvider).go(RoutePaths.studio);
        await tester.pumpAndSettle();

        expect(find.byType(HomeSkeletonPage), findsOneWidget);

        container
            .read(sessionControllerProvider.notifier)
            .signIn(
              userId: 'creator-1',
              displayName: 'Solo Creator',
              role: AuthRole.creator,
            );
        container.read(appRouterProvider).go(RoutePaths.studio);
        await tester.pumpAndSettle();

        expect(find.byType(StudioSkeletonPage), findsOneWidget);
      },
    );

    testWidgets('redirects disabled feature route /live to /coming-soon', (
      tester,
    ) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const DocVietApp(),
        ),
      );
      await tester.pumpAndSettle();

      container.read(appRouterProvider).go(RoutePaths.live);
      await tester.pumpAndSettle();

      expect(find.byType(ComingSoonSkeletonPage), findsOneWidget);
    });

    testWidgets('renders NotFoundSkeletonPage for unknown routes', (
      tester,
    ) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const DocVietApp(),
        ),
      );
      await tester.pumpAndSettle();

      container.read(appRouterProvider).go('/unknown-route-xyz');
      await tester.pumpAndSettle();

      expect(find.byType(NotFoundSkeletonPage), findsOneWidget);
    });
  });
}

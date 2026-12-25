import 'package:docviet_frontend/app/app.dart';
import 'package:docviet_frontend/app/router/app_router.dart';
import 'package:docviet_frontend/app/router/route_paths.dart';
import 'package:docviet_frontend/app/router/skeleton_pages.dart';
import 'package:docviet_frontend/core/auth/auth_role.dart';
import 'package:docviet_frontend/core/error/error_codes.dart';
import 'package:docviet_frontend/core/error/failure.dart';
import 'package:docviet_frontend/core/error/result.dart';
import 'package:docviet_frontend/features/auth/data/datasources/browser_oauth_launcher.dart';
import 'package:docviet_frontend/features/auth/domain/entities/auth_session_entity.dart';
import 'package:docviet_frontend/features/auth/domain/repositories/auth_repository.dart';
import 'package:docviet_frontend/features/auth/presentation/controllers/auth_providers.dart';
import 'package:docviet_frontend/features/auth/presentation/pages/auth_callback_page.dart';
import 'package:docviet_frontend/features/auth/presentation/pages/login_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

final class _MockAuthRepository extends Mock implements AuthRepository {}

final class _FakeOAuthLauncher implements OAuthRedirectLauncher {
  Uri? launched;

  @override
  Future<void> launch(Uri authorizationUri) async {
    launched = authorizationUri;
  }

  @override
  String currentLocationPath() => '/';
}

void main() {
  group('LoginPage & AuthCallbackPage widget tests', () {
    for (final viewport in const <Size>[
      Size(1920, 1080),
      Size(1280, 800),
      Size(390, 844),
    ]) {
      testWidgets(
        'LoginPage renders without overflow at ${viewport.width.toInt()}x${viewport.height.toInt()} '
        'and triggers Google OAuth redirect',
        (tester) async {
          tester.view.physicalSize = viewport;
          tester.view.devicePixelRatio = 1;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          final repo = _MockAuthRepository();
          final launcher = _FakeOAuthLauncher();
          when(() => repo.buildGoogleLoginUri(returnTo: '/profile')).thenReturn(
            Uri.parse(
              'http://localhost:5000/api/v1/auth/google/start?returnTo=%2Fprofile',
            ),
          );

          final container = ProviderContainer(
            overrides: [
              authRepositoryProvider.overrideWithValue(repo),
              oauthRedirectLauncherProvider.overrideWithValue(launcher),
            ],
          );
          addTearDown(container.dispose);

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: const DocVietApp(),
            ),
          );
          await tester.pumpAndSettle();

          container
              .read(appRouterProvider)
              .go('/login?from=%2Fprofile&error=AUTH_USER_BANNED');
          await tester.pumpAndSettle();

          expect(find.byType(LoginPage), findsOneWidget);
          expect(find.byKey(const Key('auth_error_banner')), findsOneWidget);
          expect(
            find.text('This account has been suspended and cannot sign in.'),
            findsOneWidget,
          );
          expect(find.text('Continue with Google'), findsOneWidget);

          await tester.tap(find.byKey(const Key('google_sign_in_button')));
          await tester.pump();

          expect(
            launcher.launched.toString(),
            equals(
              'http://localhost:5000/api/v1/auth/google/start?returnTo=%2Fprofile',
            ),
          );
        },
      );
    }

    testWidgets(
      'AuthCallbackPage exchanges refresh cookie and redirects to returnTo on success',
      (tester) async {
        final repo = _MockAuthRepository();
        when(repo.refreshSession).thenAnswer(
          (_) async => AppResult.success(
            AuthSessionEntity(
              accessToken: 'fresh-access-jwt',
              expiresAtUtc: DateTime.utc(2026, 12, 26, 12, 15),
              user: const AuthUserEntity(
                id: 'u-callback-1',
                email: 'reader@docviet.dev',
                displayName: 'Reader',
                roles: <String>['Reader'],
                primaryRole: AuthRole.reader,
                ageConfirmed: false,
              ),
            ),
          ),
        );

        final container = ProviderContainer(
          overrides: [authRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const DocVietApp(),
          ),
        );
        await tester.pumpAndSettle();

        container
            .read(appRouterProvider)
            .go('${RoutePaths.authCallback}?returnTo=%2Fprofile');
        await tester.pumpAndSettle();

        expect(find.byType(ProfileSkeletonPage), findsOneWidget);
        expect(
          container.read(inMemoryAccessTokenStoreProvider).read(),
          equals('fresh-access-jwt'),
        );
      },
    );

    testWidgets(
      'AuthCallbackPage shows localized error and retry button on failure',
      (tester) async {
        final repo = _MockAuthRepository();
        when(repo.refreshSession).thenAnswer(
          (_) async => const AppResult.failure(
            Failure.unauthorized(code: ErrorCodes.authTokenReused),
          ),
        );

        final container = ProviderContainer(
          overrides: [authRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const DocVietApp(),
          ),
        );
        await tester.pumpAndSettle();

        container.read(appRouterProvider).go(RoutePaths.authCallback);
        await tester.pumpAndSettle();

        expect(find.byType(AuthCallbackPage), findsOneWidget);
        expect(find.text('Sign In Could Not Be Completed'), findsOneWidget);
        expect(find.text('Try Signing In Again'), findsOneWidget);
      },
    );
  });
}

import 'dart:async';

import 'package:docviet_frontend/core/auth/auth_role.dart';
import 'package:docviet_frontend/core/auth/session_controller.dart';
import 'package:docviet_frontend/core/error/error_codes.dart';
import 'package:docviet_frontend/core/error/failure.dart';
import 'package:docviet_frontend/core/error/result.dart';
import 'package:docviet_frontend/core/network/network_providers.dart';
import 'package:docviet_frontend/features/auth/data/datasources/browser_oauth_launcher.dart';
import 'package:docviet_frontend/features/auth/domain/entities/auth_session_entity.dart';
import 'package:docviet_frontend/features/auth/domain/repositories/auth_repository.dart';
import 'package:docviet_frontend/features/auth/presentation/controllers/auth_controller.dart';
import 'package:docviet_frontend/features/auth/presentation/controllers/auth_providers.dart';
import 'package:docviet_frontend/features/auth/presentation/controllers/auth_token_delegate_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

final class _MockAuthRepository extends Mock implements AuthRepository {}

final class _RecordingOAuthLauncher implements OAuthRedirectLauncher {
  Uri? launchedUri;
  bool shouldThrow = false;

  @override
  Future<void> launch(Uri authorizationUri) async {
    if (shouldThrow) {
      throw StateError('Launch blocked');
    }
    launchedUri = authorizationUri;
  }

  @override
  String currentLocationPath() => '/';
}

AuthSessionEntity _sampleSession({
  String token = 'jwt-token-in-ram',
  AuthRole role = AuthRole.reader,
}) {
  return AuthSessionEntity(
    accessToken: token,
    expiresAtUtc: DateTime.utc(2026, 12, 26, 12, 15),
    user: AuthUserEntity(
      id: 'user-1',
      email: 'reader@docviet.dev',
      displayName: 'DocViet Reader',
      roles: <String>[role.name],
      primaryRole: role,
      ageConfirmed: false,
    ),
  );
}

void main() {
  group('AuthController & AuthTokenDelegateImpl', () {
    test(
      'signInWithGoogle sanitizes open redirects before launching OAuth',
      () async {
        final repo = _MockAuthRepository();
        final launcher = _RecordingOAuthLauncher();

        when(() => repo.buildGoogleLoginUri(returnTo: '/profile')).thenReturn(
          Uri.parse(
            'http://localhost:5000/api/v1/auth/google/start?returnTo=%2Fprofile',
          ),
        );
        when(repo.buildGoogleLoginUri).thenReturn(
          Uri.parse('http://localhost:5000/api/v1/auth/google/start'),
        );

        final container = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(repo),
            oauthRedirectLauncherProvider.overrideWithValue(launcher),
          ],
        );
        addTearDown(container.dispose);

        await container
            .read(authControllerProvider.notifier)
            .signInWithGoogle(fromPath: '/profile');
        expect(
          launcher.launchedUri.toString(),
          contains('returnTo=%2Fprofile'),
        );

        final container2 = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(repo),
            oauthRedirectLauncherProvider.overrideWithValue(launcher),
          ],
        );
        addTearDown(container2.dispose);

        await container2
            .read(authControllerProvider.notifier)
            .signInWithGoogle(fromPath: 'https://evil.example.com');
        expect(
          launcher.launchedUri.toString(),
          equals('http://localhost:5000/api/v1/auth/google/start'),
        );
      },
    );

    test(
      'hydrateSession deduplicates concurrent calls, writes token to RAM, and updates SessionController',
      () async {
        final repo = _MockAuthRepository();
        final completer = Completer<AppResult<AuthSessionEntity>>();

        when(repo.refreshSession).thenAnswer((_) => completer.future);

        final container = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(repo),
            authTokenDelegateProvider.overrideWith(
              buildDocVietAuthTokenDelegate,
            ),
          ],
        );
        addTearDown(container.dispose);

        final controller = container.read(authControllerProvider.notifier);
        final futureA = controller.hydrateSession();
        final futureB = controller.hydrateSession();

        completer.complete(AppResult.success(_sampleSession()));
        final results = await Future.wait(
          <Future<AppResult<AuthSessionEntity>>>[futureA, futureB],
        );

        expect(results.every((r) => r.isSuccess), isTrue);
        verify(repo.refreshSession).called(1);

        final tokenStore = container.read(inMemoryAccessTokenStoreProvider);
        expect(tokenStore.read(), equals('jwt-token-in-ram'));
        expect(tokenStore.toString(), isNot(contains('jwt-token-in-ram')));

        final session = container.read(sessionControllerProvider);
        expect(session.isAuthenticated, isTrue);
        expect(session.userId, equals('user-1'));
        expect(session.email, equals('reader@docviet.dev'));

        final delegate = container.read(authTokenDelegateProvider);
        expect(delegate.readAccessToken(), equals('jwt-token-in-ram'));
      },
    );

    test(
      'signOut revokes backend session and clears RAM even when logout fails',
      () async {
        final repo = _MockAuthRepository();
        when(
          repo.refreshSession,
        ).thenAnswer((_) async => AppResult.success(_sampleSession()));
        when(
          repo.logout,
        ).thenAnswer((_) async => const AppResult.failure(Failure.network()));

        final container = ProviderContainer(
          overrides: [authRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);

        await container.read(authControllerProvider.notifier).hydrateSession();
        expect(
          container.read(inMemoryAccessTokenStoreProvider).read(),
          isNotNull,
        );
        expect(
          container.read(sessionControllerProvider).isAuthenticated,
          isTrue,
        );

        await container.read(authControllerProvider.notifier).signOut();

        expect(container.read(inMemoryAccessTokenStoreProvider).read(), isNull);
        expect(
          container.read(sessionControllerProvider).isAuthenticated,
          isFalse,
        );
        verify(repo.logout).called(1);
      },
    );

    test(
      'AuthTokenDelegateImpl refreshes token and handles onSessionExpired',
      () async {
        final repo = _MockAuthRepository();
        when(repo.refreshSession).thenAnswer(
          (_) async => AppResult.success(_sampleSession(token: 'rotated-jwt')),
        );

        final container = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(repo),
            authTokenDelegateProvider.overrideWith(
              buildDocVietAuthTokenDelegate,
            ),
          ],
        );
        addTearDown(container.dispose);

        final delegate = container.read(authTokenDelegateProvider);
        final rotated = await delegate.refreshAccessToken();

        expect(rotated, equals('rotated-jwt'));
        expect(delegate.readAccessToken(), equals('rotated-jwt'));
        expect(
          container.read(sessionControllerProvider).isAuthenticated,
          isTrue,
        );

        await delegate.onSessionExpired();

        expect(delegate.readAccessToken(), isNull);
        expect(
          container.read(sessionControllerProvider).isAuthenticated,
          isFalse,
        );
      },
    );

    test(
      'completeOAuthCallback records localized failure state on AUTH_TOKEN_REUSED',
      () async {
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

        final result = await container
            .read(authControllerProvider.notifier)
            .completeOAuthCallback();

        expect(result.isFailure, isTrue);
        final uiState = container.read(authControllerProvider);
        expect(uiState.isLoading, isFalse);
        expect(uiState.failure?.code, equals(ErrorCodes.authTokenReused));
      },
    );
  });
}

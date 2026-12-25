import 'package:docviet_frontend/app/router/route_guards.dart';
import 'package:docviet_frontend/app/router/route_paths.dart';
import 'package:docviet_frontend/core/auth/auth_role.dart';
import 'package:docviet_frontend/core/auth/user_session.dart';
import 'package:docviet_frontend/core/config/feature_flags.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const guest = UserSession.guest();
  const reader = UserSession(
    role: AuthRole.reader,
    userId: 'u-reader',
    displayName: 'Reader',
  );
  const creator = UserSession(
    role: AuthRole.creator,
    userId: 'u-creator',
    displayName: 'Creator',
  );
  const admin = UserSession(
    role: AuthRole.admin,
    userId: 'u-admin',
    displayName: 'Admin',
  );
  const defaultFlags = FeatureFlags();

  group('RouteGuards.evaluate - public routes', () {
    for (final path in <String>[RoutePaths.home, RoutePaths.stories]) {
      for (final session in <UserSession>[guest, reader, creator, admin]) {
        test('allows ${session.role.name} on $path', () {
          final redirect = RouteGuards.evaluate(
            uri: Uri.parse(path),
            session: session,
            features: defaultFlags,
          );

          expect(redirect, isNull);
        });
      }
    }
  });

  group('RouteGuards.evaluate - authentication & role matrix', () {
    test('redirects Guest from /profile to /login with encoded from', () {
      final redirect = RouteGuards.evaluate(
        uri: Uri.parse(RoutePaths.profile),
        session: guest,
        features: defaultFlags,
      );

      expect(redirect, equals('/login?from=%2Fprofile'));
    });

    test('allows authenticated roles on /profile', () {
      for (final session in <UserSession>[reader, creator, admin]) {
        final redirect = RouteGuards.evaluate(
          uri: Uri.parse(RoutePaths.profile),
          session: session,
          features: defaultFlags,
        );

        expect(redirect, isNull);
      }
    });

    test('restricts /studio and nested studio paths to Creator only', () {
      expect(
        RouteGuards.evaluate(
          uri: Uri.parse('/studio/stories/new'),
          session: guest,
          features: defaultFlags,
        ),
        equals('/login?from=%2Fstudio%2Fstories%2Fnew'),
      );
      expect(
        RouteGuards.evaluate(
          uri: Uri.parse(RoutePaths.studio),
          session: reader,
          features: defaultFlags,
        ),
        equals(RoutePaths.home),
      );
      expect(
        RouteGuards.evaluate(
          uri: Uri.parse(RoutePaths.studio),
          session: admin,
          features: defaultFlags,
        ),
        equals(RoutePaths.home),
      );
      expect(
        RouteGuards.evaluate(
          uri: Uri.parse('/studio/stories/new'),
          session: creator,
          features: defaultFlags,
        ),
        isNull,
      );
    });

    test('restricts /admin and nested admin paths to Admin only', () {
      expect(
        RouteGuards.evaluate(
          uri: Uri.parse('/admin/users'),
          session: guest,
          features: defaultFlags,
        ),
        equals('/login?from=%2Fadmin%2Fusers'),
      );
      expect(
        RouteGuards.evaluate(
          uri: Uri.parse(RoutePaths.admin),
          session: reader,
          features: defaultFlags,
        ),
        equals(RoutePaths.home),
      );
      expect(
        RouteGuards.evaluate(
          uri: Uri.parse(RoutePaths.admin),
          session: creator,
          features: defaultFlags,
        ),
        equals(RoutePaths.home),
      );
      expect(
        RouteGuards.evaluate(
          uri: Uri.parse('/admin/users'),
          session: admin,
          features: defaultFlags,
        ),
        isNull,
      );
    });
  });

  group('RouteGuards.evaluate - feature flags', () {
    for (final path in <String>[
      RoutePaths.vip,
      RoutePaths.creatorPackage,
      RoutePaths.live,
      RoutePaths.store,
    ]) {
      test('redirects $path to /coming-soon when flag is false', () {
        final redirect = RouteGuards.evaluate(
          uri: Uri.parse(path),
          session: creator,
          features: defaultFlags,
        );

        expect(redirect, equals(RoutePaths.comingSoon));
      });
    }

    test('allows /live when FeatureFlags.live is enabled', () {
      final redirect = RouteGuards.evaluate(
        uri: Uri.parse(RoutePaths.live),
        session: reader,
        features: const FeatureFlags(live: true),
      );

      expect(redirect, isNull);
    });
  });

  group('RouteGuards.evaluate - login redirect & open redirect protection', () {
    test(
      'allows Guest on /auth/callback and redirects authenticated user to safe returnTo',
      () {
        expect(
          RouteGuards.evaluate(
            uri: Uri.parse('/auth/callback?returnTo=%2Fprofile'),
            session: guest,
            features: defaultFlags,
          ),
          isNull,
        );
        expect(
          RouteGuards.evaluate(
            uri: Uri.parse('/auth/callback?returnTo=%2Fprofile'),
            session: reader,
            features: defaultFlags,
          ),
          equals('/profile'),
        );
        expect(
          RouteGuards.evaluate(
            uri: Uri.parse(
              '/auth/callback?returnTo=https%3A%2F%2Fevil.example',
            ),
            session: reader,
            features: defaultFlags,
          ),
          equals(RoutePaths.home),
        );
      },
    );

    test('allows Guest on /login', () {
      final redirect = RouteGuards.evaluate(
        uri: Uri.parse('/login?from=%2Fprofile'),
        session: guest,
        features: defaultFlags,
      );

      expect(redirect, isNull);
    });

    test('redirects authenticated user from /login to safe internal path', () {
      final redirect = RouteGuards.evaluate(
        uri: Uri.parse('/login?from=%2Fprofile'),
        session: reader,
        features: defaultFlags,
      );

      expect(redirect, equals('/profile'));
    });

    test('rejects external and scheme-relative open redirect targets', () {
      const maliciousTargets = <String>[
        'https://evil.example/phish',
        'http://evil.example',
        '//evil.example/steal',
        r'/\evil.example',
        '/login',
        'javascript:alert(1)',
      ];

      for (final target in maliciousTargets) {
        expect(
          RouteGuards.sanitizeInternalRedirect(target),
          isNull,
          reason: 'Expected "$target" to be rejected',
        );

        final redirect = RouteGuards.evaluate(
          uri: Uri(
            path: RoutePaths.login,
            queryParameters: <String, String>{'from': target},
          ),
          session: reader,
          features: defaultFlags,
        );

        expect(redirect, equals(RoutePaths.home));
      }
    });
  });
}

import 'package:docviet_frontend/app/router/route_paths.dart';
import 'package:docviet_frontend/core/auth/user_session.dart';
import 'package:docviet_frontend/core/config/feature_flags.dart';

/// Pure redirect evaluator for `go_router`.
///
/// Frontend route guards exist purely for UX; real authorization is always
/// enforced by Backend policies and resource-based authorization handlers.
abstract final class RouteGuards {
  static String? evaluate({
    required Uri uri,
    required UserSession session,
    required FeatureFlags features,
  }) {
    final path = uri.path;

    // 1. Gate disabled MVP capabilities via compile-time feature flags.
    if (_isFeatureFlagDisabled(path, features)) {
      return RoutePaths.comingSoon;
    }

    // 2. Allow OAuth callback route while unauthenticated; once session is
    // hydrated, redirect cleanly to safe `returnTo` (or Home) without double-nav.
    if (path == RoutePaths.authCallback) {
      if (!session.isAuthenticated) {
        return null;
      }
      final safeTarget = sanitizeInternalRedirect(
        uri.queryParameters['returnTo'],
      );
      return safeTarget ?? RoutePaths.home;
    }

    // 3. Keep already signed-in users out of /login and honor safe `?from=`.
    if (path == RoutePaths.login) {
      if (!session.isAuthenticated) {
        return null;
      }
      final safeTarget = sanitizeInternalRedirect(uri.queryParameters['from']);
      return safeTarget ?? RoutePaths.home;
    }

    // 3. Require authentication for protected reader/creator/admin zones.
    if (_requiresAuthentication(path) && !session.isAuthenticated) {
      final from = Uri.encodeQueryComponent(uri.toString());
      return '${RoutePaths.login}?from=$from';
    }

    // 4. Enforce role-specific shells (redirect to home to avoid leaking internals).
    if (_matchesPrefix(path, RoutePaths.studio) &&
        !session.role.canAccessStudio) {
      return RoutePaths.home;
    }

    if (_matchesPrefix(path, RoutePaths.admin) &&
        !session.role.canAccessAdmin) {
      return RoutePaths.home;
    }

    return null;
  }

  /// Validates an internal redirect path to prevent open redirects.
  ///
  /// Only accepts relative app paths starting with a single `/` and rejects
  /// scheme-relative (`//evil.com`), external URLs, or redirect loops to `/login`.
  static String? sanitizeInternalRedirect(String? rawTarget) {
    if (rawTarget == null || rawTarget.isEmpty) {
      return null;
    }

    final trimmed = rawTarget.trim();
    if (!trimmed.startsWith('/') ||
        trimmed.startsWith('//') ||
        trimmed.contains(r'\')) {
      return null;
    }

    final parsed = Uri.tryParse(trimmed);
    if (parsed == null || parsed.hasScheme || parsed.hasAuthority) {
      return null;
    }

    if (parsed.path == RoutePaths.login ||
        parsed.path == RoutePaths.authCallback) {
      return null;
    }

    return parsed.toString();
  }

  static bool _isFeatureFlagDisabled(String path, FeatureFlags features) {
    if (_matchesPrefix(path, RoutePaths.vip)) {
      return !features.vipReader;
    }
    if (_matchesPrefix(path, RoutePaths.creatorPackage)) {
      return !features.creatorPackage;
    }
    if (_matchesPrefix(path, RoutePaths.live)) {
      return !features.live;
    }
    if (_matchesPrefix(path, RoutePaths.store)) {
      return !features.store;
    }
    return false;
  }

  static bool _requiresAuthentication(String path) {
    return _matchesPrefix(path, RoutePaths.profile) ||
        _matchesPrefix(path, RoutePaths.studio) ||
        _matchesPrefix(path, RoutePaths.admin);
  }

  static bool _matchesPrefix(String path, String prefix) {
    return path == prefix || path.startsWith('$prefix/');
  }
}

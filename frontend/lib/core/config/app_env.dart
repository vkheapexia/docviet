import 'package:docviet_frontend/core/config/feature_flags.dart';
import 'package:flutter/foundation.dart';

/// Public runtime configuration injected via `--dart-define-from-file`.
///
/// Secrets MUST NEVER be placed here; anything bundled in Flutter client code
/// is publicly extractable.
@immutable
final class AppEnv {
  const AppEnv({
    required this.apiBaseUrl,
    required this.googleOAuthClientId,
    required this.facebookAppId,
    required this.features,
  });

  /// Reads public environment values from compile-time `--dart-define` entries.
  factory AppEnv.fromEnvironment() {
    return AppEnv(
      apiBaseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://127.0.0.1:5000',
      ),
      googleOAuthClientId: const String.fromEnvironment(
        'GOOGLE_OAUTH_CLIENT_ID',
      ),
      facebookAppId: const String.fromEnvironment('FACEBOOK_APP_ID'),
      features: FeatureFlags.fromEnvironment(),
    );
  }

  final String apiBaseUrl;
  final String googleOAuthClientId;
  final String facebookAppId;
  final FeatureFlags features;

  /// Normalized API base URI without a trailing slash.
  Uri get apiBaseUri {
    final trimmed = apiBaseUrl.trim();
    final normalized =
        trimmed.endsWith('/')
            ? trimmed.substring(0, trimmed.length - 1)
            : trimmed;
    return Uri.parse(normalized);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AppEnv &&
            other.apiBaseUrl == apiBaseUrl &&
            other.googleOAuthClientId == googleOAuthClientId &&
            other.facebookAppId == facebookAppId &&
            other.features == features);
  }

  @override
  int get hashCode =>
      Object.hash(apiBaseUrl, googleOAuthClientId, facebookAppId, features);
}

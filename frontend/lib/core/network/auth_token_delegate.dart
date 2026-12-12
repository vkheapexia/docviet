/// Abstraction bridging `AuthInterceptor` with the in-memory session and
/// OAuth token refresh lifecycle (implemented fully in DV-013).
///
/// Keeping this separate preserves Open/Closed design and ensures access tokens
/// are strictly read from memory — never from `localStorage`.
abstract interface class AuthTokenDelegate {
  /// Returns the current in-memory JWT access token, or `null` for Guests.
  String? readAccessToken();

  /// Attempts to rotate the refresh token (HttpOnly cookie on Web or
  /// `flutter_secure_storage` on Mobile) and returns the new access token,
  /// or `null` if the session cannot be refreshed.
  Future<String?> refreshAccessToken();

  /// Called when token refresh fails or token reuse is detected so the app
  /// clears in-memory session state and triggers route guards.
  Future<void> onSessionExpired();
}

/// Default no-op delegate used before OAuth endpoints are wired in DV-013.
final class NoopAuthTokenDelegate implements AuthTokenDelegate {
  const NoopAuthTokenDelegate();

  @override
  String? readAccessToken() => null;

  @override
  Future<String?> refreshAccessToken() async => null;

  @override
  Future<void> onSessionExpired() async {}
}

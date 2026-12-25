/// Platform abstraction for refresh token persistence.
///
/// - On **Web (Phase 1)**, refresh tokens are stored exclusively by the browser
///   in an `HttpOnly; Secure; SameSite=Strict` cookie managed by `DocViet.Api`;
///   JavaScript never reads or writes the refresh token (`usesHttpOnlyCookie` is
///   `true`).
/// - On **Mobile (Phase 3)**, refresh tokens will be persisted in iOS Keychain
///   / Android Keystore (`flutter_secure_storage`).
abstract interface class RefreshTokenStorage {
  bool get usesHttpOnlyCookie;

  Future<String?> read();

  Future<void> write(String token);

  Future<void> clear();
}

/// Web implementation delegating refresh token lifecycle entirely to the
/// browser's `HttpOnly` cookie jar (never touches `localStorage`).
final class PlatformRefreshTokenStorage implements RefreshTokenStorage {
  const PlatformRefreshTokenStorage();

  @override
  bool get usesHttpOnlyCookie => true;

  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String token) async {}

  @override
  Future<void> clear() async {}
}

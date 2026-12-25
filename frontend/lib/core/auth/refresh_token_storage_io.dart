/// Platform abstraction for refresh token persistence.
///
/// - On **Web (Phase 1)**, refresh tokens stay strictly in `HttpOnly` cookies.
/// - On **Mobile / IO (Phase 3)**, this adapter wraps Keychain/Keystore secure
///   storage (in-memory fallback on VM/tests until native targets are enabled).
abstract interface class RefreshTokenStorage {
  bool get usesHttpOnlyCookie;

  Future<String?> read();

  Future<void> write(String token);

  Future<void> clear();
}

/// IO/VM secure-storage adapter (in-memory delegate for non-Web unit tests;
/// backed by `flutter_secure_storage` when Mobile targets arrive in Phase 3).
final class PlatformRefreshTokenStorage implements RefreshTokenStorage {
  String? _token;

  @override
  bool get usesHttpOnlyCookie => false;

  @override
  Future<String?> read() async => _token;

  @override
  Future<void> write(String token) async {
    final trimmed = token.trim();
    _token = trimmed.isEmpty ? null : trimmed;
  }

  @override
  Future<void> clear() async {
    _token = null;
  }
}

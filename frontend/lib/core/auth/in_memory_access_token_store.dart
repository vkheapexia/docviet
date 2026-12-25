/// Holds the short-lived JWT access token strictly in application RAM.
///
/// Never persists to `localStorage`, `sessionStorage`, or logs (ADR-0005).
final class InMemoryAccessTokenStore {
  String? _accessToken;

  String? read() => _accessToken;

  void write(String? token) {
    final normalized = token?.trim();
    _accessToken = (normalized == null || normalized.isEmpty)
        ? null
        : normalized;
  }

  void clear() {
    _accessToken = null;
  }

  @override
  String toString() =>
      'InMemoryAccessTokenStore(hasToken: ${_accessToken != null})';
}

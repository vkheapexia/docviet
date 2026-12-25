/// Canonical HTTP header names and request `extra` keys shared across
/// DocViet's networking layer.
abstract final class ApiHeaders {
  static const String accept = 'Accept';
  static const String acceptLanguage = 'Accept-Language';
  static const String authorization = 'Authorization';
  static const String cookie = 'Cookie';
  static const String setCookie = 'Set-Cookie';
  static const String idempotencyKey = 'Idempotency-Key';
  static const String requestId = 'X-Request-Id';
  static const String retryAfter = 'Retry-After';
  static const String csrf = 'X-DocViet-Csrf';
  static const String csrfValue = '1';

  static const String jsonMediaType = 'application/json';
  static const String problemJsonMediaType = 'application/problem+json';

  /// Headers whose values must never appear in logs or diagnostics.
  static const Set<String> sensitiveHeaderNames = <String>{
    'authorization',
    'cookie',
    'set-cookie',
    'proxy-authorization',
  };
}

/// Standardized `RequestOptions.extra` keys used to coordinate interceptors.
abstract final class ApiRequestExtras {
  /// Marks requests (e.g. OAuth login, token refresh) that must skip attaching
  /// a Bearer access token and skip automatic 401 refresh interception.
  static const String skipAuth = 'docviet.skipAuth';

  /// Internal guard preventing an infinite 401 refresh loop on the same request.
  static const String authRetried = 'docviet.authRetried';

  /// Internal counter tracking transient retry attempts in `RetryInterceptor`.
  static const String retryAttempt = 'docviet.retryAttempt';

  /// Disables automatic transient retry for a specific request when `true`.
  static const String disableRetry = 'docviet.disableRetry';
}

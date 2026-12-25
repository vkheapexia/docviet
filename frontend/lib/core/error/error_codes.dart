/// Canonical `UPPER_SNAKE_CASE` error codes aligned with `DocViet.Api`
/// (`DocVietProblemDetails.cs`) and client-side transport failures.
abstract final class ErrorCodes {
  // Backend RFC 9457 error codes
  static const String validationFailed = 'VALIDATION_FAILED';
  static const String invalidRequest = 'INVALID_REQUEST';
  static const String authRequired = 'AUTH_REQUIRED';
  static const String authTokenExpired = 'AUTH_TOKEN_EXPIRED';
  static const String authTokenReused = 'AUTH_TOKEN_REUSED';
  static const String authUserBanned = 'AUTH_USER_BANNED';
  static const String authOAuthStateInvalid = 'AUTH_OAUTH_STATE_INVALID';
  static const String authOAuthFailed = 'AUTH_OAUTH_FAILED';
  static const String authEmailNotVerified = 'AUTH_EMAIL_NOT_VERIFIED';
  static const String authCsrfValidationFailed = 'AUTH_CSRF_VALIDATION_FAILED';
  static const String forbidden = 'FORBIDDEN';
  static const String chapterLocked = 'CHAPTER_LOCKED';
  static const String ageConfirmationRequired = 'AGE_CONFIRMATION_REQUIRED';
  static const String resourceNotFound = 'RESOURCE_NOT_FOUND';
  static const String storyNotFound = 'STORY_NOT_FOUND';
  static const String methodNotAllowed = 'METHOD_NOT_ALLOWED';
  static const String conflict = 'CONFLICT';
  static const String chapterNumberTaken = 'CHAPTER_NUMBER_TAKEN';
  static const String chapterAlreadyPublished = 'CHAPTER_ALREADY_PUBLISHED';
  static const String staleVersion = 'STALE_VERSION';
  static const String rateLimited = 'RATE_LIMITED';
  static const String internalError = 'INTERNAL_ERROR';

  // Client-side transport error codes
  static const String networkUnavailable = 'NETWORK_UNAVAILABLE';
  static const String requestTimeout = 'REQUEST_TIMEOUT';
  static const String requestCancelled = 'REQUEST_CANCELLED';
  static const String unexpectedError = 'UNEXPECTED_ERROR';

  // Field-level validation codes
  static const String fieldRequired = 'REQUIRED';
  static const String storyTitleRequired = 'STORY_TITLE_REQUIRED';
}

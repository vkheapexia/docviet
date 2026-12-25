import 'package:docviet_frontend/core/error/error_codes.dart';
import 'package:docviet_frontend/core/error/failure.dart';
import 'package:docviet_frontend/core/error/problem_details_dto.dart';
import 'package:docviet_frontend/l10n/generated/app_localizations.dart';

/// Maps standardized [Failure] instances to localized ARB strings without ever
/// exposing raw backend text or exception details.
extension FailureL10n on Failure {
  String toLocalizedMessage(AppLocalizations l10n) {
    if (this case RateLimitedFailure(:final retryAfterSeconds?)) {
      return l10n.error_rate_limited_with_retry(retryAfterSeconds);
    }

    final byCode = _localizedByErrorCode(code, l10n);
    if (byCode != null) {
      return byCode;
    }

    return switch (this) {
      NetworkFailure() => l10n.error_network_unavailable,
      TimeoutFailure() => l10n.error_request_timeout,
      CancelledFailure() => l10n.error_request_cancelled,
      ValidationFailure() => l10n.error_validation_failed,
      UnauthorizedFailure() => l10n.error_auth_required,
      ForbiddenFailure() => l10n.error_forbidden,
      NotFoundFailure() => l10n.error_resource_not_found,
      ConflictFailure() => l10n.error_conflict,
      PreconditionFailure() => l10n.error_stale_version,
      RateLimitedFailure() => l10n.error_rate_limited,
      ServerFailure() => l10n.error_internal_server,
      UnexpectedFailure() => l10n.error_unexpected,
    };
  }

  /// Returns a localized trace reference string (e.g. `Reference ID: abc123`)
  /// when the failure carries a backend W3C `traceId`.
  String? toLocalizedTraceLabel(AppLocalizations l10n) {
    final traceId = traceIdOrNull;
    if (traceId == null || traceId.isEmpty) {
      return null;
    }
    return l10n.error_trace_id(traceId);
  }

  static String? _localizedByErrorCode(String code, AppLocalizations l10n) {
    return switch (code.toUpperCase()) {
      ErrorCodes.networkUnavailable => l10n.error_network_unavailable,
      ErrorCodes.requestTimeout => l10n.error_request_timeout,
      ErrorCodes.requestCancelled => l10n.error_request_cancelled,
      ErrorCodes.validationFailed => l10n.error_validation_failed,
      ErrorCodes.invalidRequest => l10n.error_invalid_request,
      ErrorCodes.authRequired => l10n.error_auth_required,
      ErrorCodes.authTokenExpired => l10n.error_auth_token_expired,
      ErrorCodes.authTokenReused => l10n.error_auth_token_reused,
      ErrorCodes.authUserBanned => l10n.error_auth_user_banned,
      ErrorCodes.authOAuthStateInvalid => l10n.error_auth_oauth_state_invalid,
      ErrorCodes.authOAuthFailed => l10n.error_auth_oauth_failed,
      ErrorCodes.authEmailNotVerified => l10n.error_auth_email_not_verified,
      ErrorCodes.authCsrfValidationFailed =>
        l10n.error_auth_csrf_validation_failed,
      ErrorCodes.forbidden => l10n.error_forbidden,
      ErrorCodes.chapterLocked => l10n.error_chapter_locked,
      ErrorCodes.ageConfirmationRequired =>
        l10n.error_age_confirmation_required,
      ErrorCodes.resourceNotFound => l10n.error_resource_not_found,
      ErrorCodes.storyNotFound => l10n.error_story_not_found,
      ErrorCodes.conflict => l10n.error_conflict,
      ErrorCodes.chapterNumberTaken => l10n.error_chapter_number_taken,
      ErrorCodes.chapterAlreadyPublished =>
        l10n.error_chapter_already_published,
      ErrorCodes.staleVersion => l10n.error_stale_version,
      ErrorCodes.rateLimited => l10n.error_rate_limited,
      ErrorCodes.internalError => l10n.error_internal_server,
      _ => null,
    };
  }
}

/// Maps field-level validation codes from RFC 9457 `errors[]` to ARB strings.
extension FieldErrorL10n on FieldErrorDto {
  String toLocalizedMessage(AppLocalizations l10n) {
    return switch (code.toUpperCase()) {
      ErrorCodes.fieldRequired => l10n.error_field_required,
      ErrorCodes.storyTitleRequired => l10n.error_field_story_title_required,
      _ => l10n.error_field_invalid,
    };
  }
}

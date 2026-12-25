import 'package:docviet_frontend/core/error/error_codes.dart';
import 'package:docviet_frontend/core/error/failure.dart';
import 'package:docviet_frontend/core/error/failure_l10n.dart';
import 'package:docviet_frontend/core/error/problem_details_dto.dart';
import 'package:docviet_frontend/l10n/generated/app_localizations_en.dart';
import 'package:docviet_frontend/l10n/generated/app_localizations_vi.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = AppLocalizationsEn();
  final vi = AppLocalizationsVi();

  group('FailureL10n', () {
    test('maps known backend codes to distinct en and vi ARB strings', () {
      const locked = Failure.forbidden(code: ErrorCodes.chapterLocked);
      expect(locked.toLocalizedMessage(en), equals(en.error_chapter_locked));
      expect(locked.toLocalizedMessage(vi), equals(vi.error_chapter_locked));
      expect(
        locked.toLocalizedMessage(en),
        isNot(locked.toLocalizedMessage(vi)),
      );

      const ageGate = Failure.forbidden(
        code: ErrorCodes.ageConfirmationRequired,
      );
      expect(
        ageGate.toLocalizedMessage(en),
        equals(en.error_age_confirmation_required),
      );
      expect(
        ageGate.toLocalizedMessage(vi),
        equals(vi.error_age_confirmation_required),
      );

      const storyMissing = Failure.notFound(code: ErrorCodes.storyNotFound);
      expect(
        storyMissing.toLocalizedMessage(vi),
        equals(vi.error_story_not_found),
      );

      const stale = Failure.precondition();
      expect(stale.toLocalizedMessage(en), equals(en.error_stale_version));
      expect(stale.toLocalizedMessage(vi), equals(vi.error_stale_version));

      const banned = Failure.forbidden(code: ErrorCodes.authUserBanned);
      expect(banned.toLocalizedMessage(en), equals(en.error_auth_user_banned));
      expect(banned.toLocalizedMessage(vi), equals(vi.error_auth_user_banned));

      const oauthState = Failure.validation(
        code: ErrorCodes.authOAuthStateInvalid,
      );
      expect(
        oauthState.toLocalizedMessage(en),
        equals(en.error_auth_oauth_state_invalid),
      );
      expect(
        oauthState.toLocalizedMessage(vi),
        equals(vi.error_auth_oauth_state_invalid),
      );
    });

    test('formats rate limit retry countdown placeholder in en and vi', () {
      const rateLimited = Failure.rateLimited(retryAfterSeconds: 45);
      expect(
        rateLimited.toLocalizedMessage(en),
        equals(en.error_rate_limited_with_retry(45)),
      );
      expect(rateLimited.toLocalizedMessage(en), contains('45'));

      expect(
        rateLimited.toLocalizedMessage(vi),
        equals(vi.error_rate_limited_with_retry(45)),
      );
      expect(rateLimited.toLocalizedMessage(vi), contains('45'));

      const noRetryAfter = Failure.rateLimited();
      expect(
        noRetryAfter.toLocalizedMessage(vi),
        equals(vi.error_rate_limited),
      );
    });

    test('falls back to Failure variant message for unknown backend codes', () {
      const unknownConflict = Failure.conflict(code: 'FUTURE_CONFLICT_CODE');
      expect(unknownConflict.toLocalizedMessage(en), equals(en.error_conflict));
      expect(unknownConflict.toLocalizedMessage(vi), equals(vi.error_conflict));
    });

    test('formats optional traceId label and field error codes', () {
      const withTrace = Failure.server(traceId: 'abc123');
      expect(withTrace.toLocalizedTraceLabel(en), contains('abc123'));
      expect(withTrace.toLocalizedTraceLabel(vi), contains('abc123'));
      expect(const Failure.network().toLocalizedTraceLabel(en), isNull);

      const titleError = FieldErrorDto(
        field: 'title',
        code: ErrorCodes.storyTitleRequired,
      );
      expect(
        titleError.toLocalizedMessage(en),
        equals(en.error_field_story_title_required),
      );
      expect(
        titleError.toLocalizedMessage(vi),
        equals(vi.error_field_story_title_required),
      );

      const unknownField = FieldErrorDto(field: 'slug', code: 'UNKNOWN_RULE');
      expect(
        unknownField.toLocalizedMessage(vi),
        equals(vi.error_field_invalid),
      );
    });
  });
}

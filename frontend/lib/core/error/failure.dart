import 'package:docviet_frontend/core/error/error_codes.dart';
import 'package:docviet_frontend/core/error/problem_details_dto.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

/// Standardized sealed failure hierarchy consumed by repositories and UI.
///
/// Implements [Exception] so callers can either wrap it in `AppResult` or
/// throw it directly inside Riverpod `AsyncValue.guard`.
@freezed
sealed class Failure with _$Failure implements Exception {
  const Failure._();

  const factory Failure.network({
    @Default(ErrorCodes.networkUnavailable) String code,
  }) = NetworkFailure;

  const factory Failure.timeout({
    @Default(ErrorCodes.requestTimeout) String code,
  }) = TimeoutFailure;

  const factory Failure.cancelled({
    @Default(ErrorCodes.requestCancelled) String code,
  }) = CancelledFailure;

  const factory Failure.validation({
    @Default(ErrorCodes.validationFailed) String code,
    @Default(<FieldErrorDto>[]) List<FieldErrorDto> fieldErrors,
    String? traceId,
    Map<String, Object?>? params,
  }) = ValidationFailure;

  const factory Failure.unauthorized({
    @Default(ErrorCodes.authRequired) String code,
    String? traceId,
    Map<String, Object?>? params,
  }) = UnauthorizedFailure;

  const factory Failure.forbidden({
    @Default(ErrorCodes.forbidden) String code,
    String? traceId,
    Map<String, Object?>? params,
  }) = ForbiddenFailure;

  const factory Failure.notFound({
    @Default(ErrorCodes.resourceNotFound) String code,
    String? traceId,
    Map<String, Object?>? params,
  }) = NotFoundFailure;

  const factory Failure.conflict({
    @Default(ErrorCodes.conflict) String code,
    String? traceId,
    Map<String, Object?>? params,
  }) = ConflictFailure;

  const factory Failure.precondition({
    @Default(ErrorCodes.staleVersion) String code,
    String? traceId,
    Map<String, Object?>? params,
  }) = PreconditionFailure;

  const factory Failure.rateLimited({
    @Default(ErrorCodes.rateLimited) String code,
    int? retryAfterSeconds,
    String? traceId,
    Map<String, Object?>? params,
  }) = RateLimitedFailure;

  const factory Failure.server({
    @Default(ErrorCodes.internalError) String code,
    int? statusCode,
    String? traceId,
    Map<String, Object?>? params,
  }) = ServerFailure;

  const factory Failure.unexpected({
    @Default(ErrorCodes.unexpectedError) String code,
    String? traceId,
  }) = UnexpectedFailure;

  /// Returns the backend W3C `traceId` if this failure originated from an HTTP
  /// Problem Details payload.
  String? get traceIdOrNull => switch (this) {
    NetworkFailure() || TimeoutFailure() || CancelledFailure() => null,
    ValidationFailure(:final traceId) => traceId,
    UnauthorizedFailure(:final traceId) => traceId,
    ForbiddenFailure(:final traceId) => traceId,
    NotFoundFailure(:final traceId) => traceId,
    ConflictFailure(:final traceId) => traceId,
    PreconditionFailure(:final traceId) => traceId,
    RateLimitedFailure(:final traceId) => traceId,
    ServerFailure(:final traceId) => traceId,
    UnexpectedFailure(:final traceId) => traceId,
  };

  /// `true` when the Reader exceeded `FreeChapterLimit`.
  bool get isChapterLocked =>
      this is ForbiddenFailure && code == ErrorCodes.chapterLocked;

  /// `true` when reading a `Mature18Plus` story requires age confirmation.
  bool get requiresAgeConfirmation =>
      this is ForbiddenFailure && code == ErrorCodes.ageConfirmationRequired;

  /// `true` when the user must sign in (e.g. Guest hitting locked Chapter 2).
  bool get requiresAuthentication => this is UnauthorizedFailure;
}

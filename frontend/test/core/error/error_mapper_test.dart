import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:docviet_frontend/core/error/error_codes.dart';
import 'package:docviet_frontend/core/error/error_mapper.dart';
import 'package:docviet_frontend/core/error/failure.dart';
import 'package:docviet_frontend/core/error/problem_details_dto.dart';
import 'package:docviet_frontend/core/error/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  RequestOptions dummyOptions() => RequestOptions(path: '/stories');

  DioException badResponse({
    required int statusCode,
    required Object? data,
    Map<String, List<String>>? headers,
  }) {
    final options = dummyOptions();
    return DioException.badResponse(
      statusCode: statusCode,
      requestOptions: options,
      response: Response<Object?>(
        requestOptions: options,
        statusCode: statusCode,
        data: data,
        headers: Headers.fromMap(
          headers ??
              const <String, List<String>>{
                'content-type': <String>['application/problem+json'],
              },
        ),
      ),
    );
  }

  group('ErrorMapper RFC 9457 mapping', () {
    test(
      'maps 400 validation Problem Details with field errors and traceId',
      () {
        final failure = ErrorMapper.fromDioException(
          badResponse(
            statusCode: 400,
            data: <String, Object?>{
              'type':
                  'https://datatracker.ietf.org/doc/html/rfc9110#section-15.5.1',
              'title': 'Bad Request',
              'status': 400,
              'code': 'VALIDATION_FAILED',
              'traceId': 'trace-val-001',
              'errors': <Map<String, Object?>>[
                <String, Object?>{
                  'field': 'title',
                  'code': 'STORY_TITLE_REQUIRED',
                },
              ],
            },
          ),
        );

        expect(
          failure,
          equals(
            const Failure.validation(
              traceId: 'trace-val-001',
              fieldErrors: <FieldErrorDto>[
                FieldErrorDto(
                  field: 'title',
                  code: ErrorCodes.storyTitleRequired,
                ),
              ],
            ),
          ),
        );
        expect(failure.traceIdOrNull, equals('trace-val-001'));
      },
    );

    test('maps 401 unauthorized and exposes requiresAuthentication', () {
      final failure = ErrorMapper.fromDioException(
        badResponse(
          statusCode: 401,
          data: <String, Object?>{
            'status': 401,
            'code': 'AUTH_REQUIRED',
            'traceId': 'trace-401',
          },
        ),
      );

      expect(failure, isA<UnauthorizedFailure>());
      expect(failure.code, equals(ErrorCodes.authRequired));
      expect(failure.requiresAuthentication, isTrue);
    });

    test('maps 403 CHAPTER_LOCKED and AGE_CONFIRMATION_REQUIRED flags', () {
      final locked = ErrorMapper.fromDioException(
        badResponse(
          statusCode: 403,
          data: <String, Object?>{
            'status': 403,
            'code': 'chapter_locked',
            'traceId': 'trace-locked',
          },
        ),
      );
      expect(locked, isA<ForbiddenFailure>());
      expect(locked.code, equals(ErrorCodes.chapterLocked));
      expect(locked.isChapterLocked, isTrue);
      expect(locked.requiresAgeConfirmation, isFalse);

      final ageGate = ErrorMapper.fromDioException(
        badResponse(
          statusCode: 403,
          data: <String, Object?>{
            'status': 403,
            'code': 'AGE_CONFIRMATION_REQUIRED',
            'traceId': 'trace-18plus',
          },
        ),
      );
      expect(ageGate.requiresAgeConfirmation, isTrue);
      expect(ageGate.isChapterLocked, isFalse);
    });

    test('maps 404, 409, 412, and 500 RFC 9457 payloads accurately', () {
      final notFound = ErrorMapper.fromDioException(
        badResponse(
          statusCode: 404,
          data: <String, Object?>{
            'status': 404,
            'code': 'STORY_NOT_FOUND',
            'traceId': 'trace-404',
          },
        ),
      );
      expect(
        notFound,
        equals(
          const Failure.notFound(
            code: ErrorCodes.storyNotFound,
            traceId: 'trace-404',
          ),
        ),
      );

      final conflict = ErrorMapper.fromDioException(
        badResponse(
          statusCode: 409,
          data: <String, Object?>{
            'status': 409,
            'code': 'CHAPTER_NUMBER_TAKEN',
            'traceId': 'trace-409',
          },
        ),
      );
      expect(
        conflict,
        equals(
          const Failure.conflict(
            code: ErrorCodes.chapterNumberTaken,
            traceId: 'trace-409',
          ),
        ),
      );

      final stale = ErrorMapper.fromDioException(
        badResponse(
          statusCode: 412,
          data: <String, Object?>{
            'status': 412,
            'code': 'STALE_VERSION',
            'traceId': 'trace-412',
          },
        ),
      );
      expect(stale, equals(const Failure.precondition(traceId: 'trace-412')));

      final server = ErrorMapper.fromDioException(
        badResponse(
          statusCode: 500,
          data: <String, Object?>{
            'status': 500,
            'code': 'INTERNAL_ERROR',
            'traceId': 'trace-500',
          },
        ),
      );
      expect(
        server,
        equals(const Failure.server(statusCode: 500, traceId: 'trace-500')),
      );
    });

    test(
      'extracts 429 retryAfterSeconds from params or Retry-After header',
      () {
        final fromParams = ErrorMapper.fromDioException(
          badResponse(
            statusCode: 429,
            data: <String, Object?>{
              'status': 429,
              'code': 'RATE_LIMITED',
              'traceId': 'trace-429-a',
              'params': <String, Object?>{'retryAfterSeconds': 45},
            },
          ),
        );
        expect(
          fromParams,
          equals(
            const Failure.rateLimited(
              retryAfterSeconds: 45,
              traceId: 'trace-429-a',
              params: <String, Object?>{'retryAfterSeconds': 45},
            ),
          ),
        );

        final fromHeader = ErrorMapper.fromDioException(
          badResponse(
            statusCode: 429,
            data: jsonEncode(<String, Object?>{
              'status': 429,
              'code': 'RATE_LIMITED',
              'traceId': 'trace-429-b',
            }),
            headers: const <String, List<String>>{
              'Retry-After': <String>['30'],
            },
          ),
        );
        expect(fromHeader, isA<RateLimitedFailure>());
        expect(
          (fromHeader as RateLimitedFailure).retryAfterSeconds,
          equals(30),
        );
      },
    );

    test('falls back safely when payload is plain text or malformed JSON', () {
      final failure = ErrorMapper.fromDioException(
        badResponse(
          statusCode: 503,
          data: '<html>Upstream stack trace SENSITIVE_DETAIL</html>',
        ),
      );

      expect(failure, isA<ServerFailure>());
      expect(failure.code, equals(ErrorCodes.internalError));
      expect(failure.traceIdOrNull, isNull);
    });
  });

  group('ErrorMapper transport exceptions and guardApiCall', () {
    test('maps timeout, network, cancel, and pre-wrapped failures', () {
      final options = dummyOptions();

      expect(
        ErrorMapper.fromDioException(
          DioException.connectionTimeout(
            timeout: const Duration(seconds: 5),
            requestOptions: options,
          ),
        ),
        equals(const Failure.timeout()),
      );

      expect(
        ErrorMapper.fromDioException(
          DioException.connectionError(
            requestOptions: options,
            reason: 'offline',
          ),
        ),
        equals(const Failure.network()),
      );

      expect(
        ErrorMapper.fromDioException(
          DioException.requestCancelled(
            requestOptions: options,
            reason: 'user navigation',
          ),
        ),
        equals(const Failure.cancelled()),
      );

      const preMapped = Failure.notFound(code: ErrorCodes.storyNotFound);
      expect(
        ErrorMapper.fromDioException(
          DioException(requestOptions: options, error: preMapped),
        ),
        equals(preMapped),
      );
    });

    test('guardApiCall wraps successes and Dio/Failure exceptions', () async {
      final ok = await guardApiCall<int>(() async => 42);
      expect(ok.isSuccess, isTrue);
      expect(ok.valueOrNull, equals(42));

      final failed = await guardApiCall<int>(
        () async =>
            throw const Failure.forbidden(code: ErrorCodes.chapterLocked),
      );
      expect(failed.isFailure, isTrue);
      expect(failed.failureOrNull?.isChapterLocked, isTrue);
    });
  });
}

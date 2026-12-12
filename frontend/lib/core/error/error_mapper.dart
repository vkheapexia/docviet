import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:docviet_frontend/core/error/error_codes.dart';
import 'package:docviet_frontend/core/error/failure.dart';
import 'package:docviet_frontend/core/error/problem_details_dto.dart';
import 'package:docviet_frontend/core/network/api_headers.dart';

/// Maps `DioException` and RFC 9457 HTTP responses into DocViet's sealed
/// [Failure] hierarchy without leaking raw server titles or stack traces.
abstract final class ErrorMapper {
  static Failure fromObject(Object error) {
    if (error is Failure) {
      return error;
    }
    if (error is DioException) {
      return fromDioException(error);
    }
    return const Failure.unexpected();
  }

  static Failure fromDioException(DioException exception) {
    final innerError = exception.error;
    if (innerError is Failure) {
      return innerError;
    }

    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const Failure.timeout();
      case DioExceptionType.cancel:
        return const Failure.cancelled();
      case DioExceptionType.connectionError:
      case DioExceptionType.badCertificate:
        return const Failure.network();
      case DioExceptionType.badResponse:
        return fromResponse(
          statusCode: exception.response?.statusCode,
          data: exception.response?.data,
          headers: exception.response?.headers.map,
        );
      case DioExceptionType.unknown:
        if (exception.response != null) {
          return fromResponse(
            statusCode: exception.response?.statusCode,
            data: exception.response?.data,
            headers: exception.response?.headers.map,
          );
        }
        return const Failure.unexpected();
    }
  }

  static Failure fromResponse({
    required int? statusCode,
    required Object? data,
    Map<String, List<String>>? headers,
  }) {
    final problem = _tryParseProblemDetails(data);
    final effectiveStatus = statusCode ?? problem?.status;
    final traceId = _nonEmptyOrNull(problem?.traceId);
    final params = problem?.params;
    final code = _normalizeCode(problem?.code, effectiveStatus);

    return switch (effectiveStatus) {
      400 => Failure.validation(
        code: code,
        fieldErrors: problem?.errors ?? const <FieldErrorDto>[],
        traceId: traceId,
        params: params,
      ),
      401 => Failure.unauthorized(code: code, traceId: traceId, params: params),
      403 => Failure.forbidden(code: code, traceId: traceId, params: params),
      404 => Failure.notFound(code: code, traceId: traceId, params: params),
      409 => Failure.conflict(code: code, traceId: traceId, params: params),
      412 => Failure.precondition(code: code, traceId: traceId, params: params),
      429 => Failure.rateLimited(
        code: code,
        retryAfterSeconds: _extractRetryAfterSeconds(params, headers),
        traceId: traceId,
        params: params,
      ),
      final int s when s >= 500 && s < 600 => Failure.server(
        code: code,
        statusCode: s,
        traceId: traceId,
        params: params,
      ),
      _ => Failure.unexpected(code: code, traceId: traceId),
    };
  }

  static ProblemDetailsDto? _tryParseProblemDetails(Object? data) {
    final map = _asJsonMap(data);
    if (map == null) {
      return null;
    }

    try {
      return ProblemDetailsDto.fromJson(map);
    } on Object {
      // Fall back to safe manual extraction if individual extension types drift.
      return ProblemDetailsDto(
        type: map['type'] is String ? map['type']! as String : null,
        title: map['title'] is String ? map['title']! as String : null,
        status: map['status'] is num ? (map['status']! as num).toInt() : null,
        instance: map['instance'] is String ? map['instance']! as String : null,
        code: map['code'] is String ? map['code']! as String : null,
        traceId: map['traceId'] is String ? map['traceId']! as String : null,
        params: _asJsonMap(map['params']),
        errors: _parseFieldErrors(map['errors']),
      );
    }
  }

  static Map<String, Object?>? _asJsonMap(Object? data) {
    if (data is Map<String, Object?>) {
      return data;
    }
    if (data is Map) {
      return <String, Object?>{
        for (final entry in data.entries) entry.key.toString(): entry.value,
      };
    }
    if (data is String) {
      final trimmed = data.trim();
      if (trimmed.startsWith('{') && trimmed.endsWith('}')) {
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is Map) {
            return <String, Object?>{
              for (final entry in decoded.entries)
                entry.key.toString(): entry.value,
            };
          }
        } on Object {
          return null;
        }
      }
    }
    return null;
  }

  static List<FieldErrorDto>? _parseFieldErrors(Object? raw) {
    if (raw is! List) {
      return null;
    }

    final parsed = <FieldErrorDto>[];
    for (final item in raw) {
      final map = _asJsonMap(item);
      if (map == null) {
        continue;
      }
      final field = map['field'];
      final code = map['code'];
      if (field is String && code is String) {
        parsed.add(
          FieldErrorDto(
            field: field,
            code: code,
            parameters: _asJsonMap(map['parameters']),
          ),
        );
      }
    }
    return parsed;
  }

  static String _normalizeCode(String? rawCode, int? statusCode) {
    final trimmed = rawCode?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      return trimmed.toUpperCase();
    }

    return switch (statusCode) {
      400 => ErrorCodes.invalidRequest,
      401 => ErrorCodes.authRequired,
      403 => ErrorCodes.forbidden,
      404 => ErrorCodes.resourceNotFound,
      405 => ErrorCodes.methodNotAllowed,
      409 => ErrorCodes.conflict,
      412 => ErrorCodes.staleVersion,
      429 => ErrorCodes.rateLimited,
      final int s when s >= 500 && s < 600 => ErrorCodes.internalError,
      _ => ErrorCodes.unexpectedError,
    };
  }

  static int? _extractRetryAfterSeconds(
    Map<String, Object?>? params,
    Map<String, List<String>>? headers,
  ) {
    final fromParams = _parsePositiveInt(params?['retryAfterSeconds']);
    if (fromParams != null) {
      return fromParams;
    }

    if (headers == null) {
      return null;
    }

    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == ApiHeaders.retryAfter.toLowerCase()) {
        for (final rawValue in entry.value) {
          final parsed = _parsePositiveInt(rawValue);
          if (parsed != null) {
            return parsed;
          }
        }
      }
    }
    return null;
  }

  static int? _parsePositiveInt(Object? raw) {
    if (raw is int) {
      return raw > 0 ? raw : null;
    }
    if (raw is num) {
      final value = raw.toInt();
      return value > 0 ? value : null;
    }
    if (raw is String) {
      final parsed = int.tryParse(raw.trim());
      if (parsed != null && parsed > 0) {
        return parsed;
      }
    }
    return null;
  }

  static String? _nonEmptyOrNull(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}

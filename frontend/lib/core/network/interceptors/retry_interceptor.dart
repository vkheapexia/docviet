import 'dart:math';

import 'package:dio/dio.dart';
import 'package:docviet_frontend/core/network/api_headers.dart';

/// Retries strictly idempotent requests (`GET`/`HEAD`/`OPTIONS` or explicit
/// `Idempotency-Key`) on transient network/gateway errors with jittered backoff.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required Dio dio,
    this.maxRetries = 2,
    this.baseDelays = const <Duration>[
      Duration(milliseconds: 300),
      Duration(milliseconds: 800),
    ],
    Future<void> Function(Duration delay)? delayFn,
    Random? random,
  }) : _dio = dio,
       _delayFn = delayFn ?? Future<void>.delayed,
       _random = random ?? Random();

  final Dio _dio;
  final int maxRetries;
  final List<Duration> baseDelays;
  final Future<void> Function(Duration delay) _delayFn;
  final Random _random;

  static const Set<String> _idempotentMethods = <String>{
    'GET',
    'HEAD',
    'OPTIONS',
  };

  static const Set<int> _retryableStatusCodes = <int>{502, 503, 504};

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = _currentAttempt(options);

    if (!_shouldRetry(err, options, attempt)) {
      handler.next(err);
      return;
    }

    final delay = _computeBackoffDelay(attempt);
    await _delayFn(delay);

    final retriedOptions = options.copyWith(
      extra: <String, dynamic>{
        ...options.extra,
        ApiRequestExtras.retryAttempt: attempt + 1,
      },
    );

    try {
      final response = await _dio.fetch<Object?>(retriedOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  bool _shouldRetry(DioException err, RequestOptions options, int attempt) {
    if (options.extra[ApiRequestExtras.disableRetry] == true) {
      return false;
    }
    if (attempt >= maxRetries) {
      return false;
    }
    if (!_isIdempotent(options)) {
      return false;
    }

    switch (err.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return true;
      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        return statusCode != null && _retryableStatusCodes.contains(statusCode);
      case DioExceptionType.sendTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.badCertificate:
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return false;
    }
  }

  bool _isIdempotent(RequestOptions options) {
    if (_idempotentMethods.contains(options.method.toUpperCase())) {
      return true;
    }
    for (final entry in options.headers.entries) {
      if (entry.key.toLowerCase() == ApiHeaders.idempotencyKey.toLowerCase()) {
        final value = entry.value?.toString().trim();
        if (value != null && value.isNotEmpty) {
          return true;
        }
      }
    }
    return false;
  }

  int _currentAttempt(RequestOptions options) {
    final raw = options.extra[ApiRequestExtras.retryAttempt];
    return raw is int ? raw : 0;
  }

  Duration _computeBackoffDelay(int attempt) {
    if (baseDelays.isEmpty) {
      return Duration.zero;
    }
    final base = attempt < baseDelays.length
        ? baseDelays[attempt]
        : baseDelays.last;
    final jitterMaxMs = (base.inMilliseconds * 0.25).round();
    if (jitterMaxMs <= 0) {
      return base;
    }
    final jitterMs = _random.nextInt(jitterMaxMs + 1);
    return base + Duration(milliseconds: jitterMs);
  }
}

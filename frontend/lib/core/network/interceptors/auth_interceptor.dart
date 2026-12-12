import 'dart:async';

import 'package:dio/dio.dart';
import 'package:docviet_frontend/core/network/api_headers.dart';
import 'package:docviet_frontend/core/network/auth_token_delegate.dart';

/// Attaches the in-memory JWT Bearer token and coordinates single-flight token
/// rotation when `DocViet.Api` responds with HTTP `401 Unauthorized`.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required Dio retryDio,
    required AuthTokenDelegate tokenDelegate,
  }) : _retryDio = retryDio,
       _tokenDelegate = tokenDelegate;

  final Dio _retryDio;
  final AuthTokenDelegate _tokenDelegate;

  Completer<String?>? _refreshCompleter;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final skipAuth = options.extra[ApiRequestExtras.skipAuth] == true;
    if (!skipAuth) {
      final token = _tokenDelegate.readAccessToken()?.trim();
      if (token != null && token.isNotEmpty) {
        options.headers[ApiHeaders.authorization] = 'Bearer $token';
      }
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final skipAuth =
        err.requestOptions.extra[ApiRequestExtras.skipAuth] == true;
    final alreadyRetried =
        err.requestOptions.extra[ApiRequestExtras.authRetried] == true;

    if (statusCode != 401 || skipAuth || alreadyRetried) {
      handler.next(err);
      return;
    }

    final hadAuthorizationHeader = _hasAuthorizationHeader(
      err.requestOptions.headers,
    );
    final refreshedToken = await _refreshTokenSingleFlight();

    if (refreshedToken == null) {
      if (hadAuthorizationHeader) {
        try {
          await _tokenDelegate.onSessionExpired();
        } on Object {
          // Never mask the original HTTP 401 failure if cleanup throws.
        }
      }
      handler.next(err);
      return;
    }

    final retriedOptions = err.requestOptions.copyWith(
      headers: <String, dynamic>{
        ...err.requestOptions.headers,
        ApiHeaders.authorization: 'Bearer $refreshedToken',
      },
      extra: <String, dynamic>{
        ...err.requestOptions.extra,
        ApiRequestExtras.authRetried: true,
      },
    );

    try {
      final response = await _retryDio.fetch<Object?>(retriedOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<String?> _refreshTokenSingleFlight() async {
    final inFlight = _refreshCompleter;
    if (inFlight != null) {
      return await inFlight.future;
    }

    final completer = Completer<String?>();
    _refreshCompleter = completer;

    try {
      final rawToken = await _tokenDelegate.refreshAccessToken();
      final normalized = rawToken == null || rawToken.trim().isEmpty
          ? null
          : rawToken.trim();
      completer.complete(normalized);
      return normalized;
    } on Object {
      completer.complete(null);
      return null;
    } finally {
      if (identical(_refreshCompleter, completer)) {
        _refreshCompleter = null;
      }
    }
  }

  static bool _hasAuthorizationHeader(Map<String, dynamic> headers) {
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == ApiHeaders.authorization.toLowerCase()) {
        final value = entry.value?.toString().trim();
        if (value != null && value.isNotEmpty) {
          return true;
        }
      }
    }
    return false;
  }
}

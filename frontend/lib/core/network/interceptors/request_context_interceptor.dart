import 'dart:math';

import 'package:dio/dio.dart';
import 'package:docviet_frontend/core/network/api_headers.dart';

/// Attaches per-request correlation (`X-Request-Id`) and active UI language
/// (`Accept-Language`) headers to every outgoing API request.
class RequestContextInterceptor extends Interceptor {
  RequestContextInterceptor({
    required String Function() readLanguageCode,
    String Function()? requestIdGenerator,
  }) : _readLanguageCode = readLanguageCode,
       _requestIdGenerator = requestIdGenerator ?? _defaultRequestId;

  final String Function() _readLanguageCode;
  final String Function() _requestIdGenerator;

  static final Random _random = Random();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final hasAcceptLanguage = _containsHeaderIgnoreCase(
      options.headers,
      ApiHeaders.acceptLanguage,
    );
    if (!hasAcceptLanguage) {
      final languageCode = _readLanguageCode().trim();
      if (languageCode.isNotEmpty) {
        options.headers[ApiHeaders.acceptLanguage] = languageCode;
      }
    }

    final hasRequestId = _containsHeaderIgnoreCase(
      options.headers,
      ApiHeaders.requestId,
    );
    if (!hasRequestId) {
      options.headers[ApiHeaders.requestId] = _requestIdGenerator();
    }

    handler.next(options);
  }

  static bool _containsHeaderIgnoreCase(
    Map<String, dynamic> headers,
    String targetName,
  ) {
    final lowerTarget = targetName.toLowerCase();
    for (final key in headers.keys) {
      if (key.toLowerCase() == lowerTarget) {
        final value = headers[key];
        if (value != null && value.toString().trim().isNotEmpty) {
          return true;
        }
      }
    }
    return false;
  }

  /// Produces an ASCII `[a-z0-9-]` correlation ID (<= 64 chars) matching
  /// `DocViet.Api.Middleware.RequestIdMiddleware`.
  static String _defaultRequestId() {
    final timestampHex = DateTime.now()
        .toUtc()
        .microsecondsSinceEpoch
        .toRadixString(16);
    final randomHigh = _random
        .nextInt(0x7fffffff)
        .toRadixString(16)
        .padLeft(8, '0');
    final randomLow = _random
        .nextInt(0x7fffffff)
        .toRadixString(16)
        .padLeft(8, '0');
    return 'fe-$timestampHex-$randomHigh$randomLow';
  }
}

import 'package:dio/dio.dart';
import 'package:docviet_frontend/core/config/app_env.dart';
import 'package:docviet_frontend/core/network/api_headers.dart';
import 'package:docviet_frontend/core/network/auth_token_delegate.dart';
import 'package:docviet_frontend/core/network/http_client_adapter_config.dart';
import 'package:docviet_frontend/core/network/interceptors/auth_interceptor.dart';
import 'package:docviet_frontend/core/network/interceptors/error_interceptor.dart';
import 'package:docviet_frontend/core/network/interceptors/request_context_interceptor.dart';
import 'package:docviet_frontend/core/network/interceptors/retry_interceptor.dart';

/// Factory constructing DocViet's standardized [Dio] HTTP client.
///
/// Interceptor order is fixed by design:
/// 1. [RequestContextInterceptor] (`Accept-Language`, `X-Request-Id`)
/// 2. [AuthInterceptor] (in-memory Bearer token + single-flight `401` refresh)
/// 3. [RetryInterceptor] (idempotent transient backoff)
/// 4. [ErrorInterceptor] (RFC 9457 -> sealed `Failure`)
abstract final class DioClientFactory {
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration sendTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  /// Normalizes [AppEnv.apiBaseUri] so every relative endpoint path targets
  /// `/api/v1` without duplicate segments.
  static String buildApiV1BaseUrl(AppEnv env) {
    final base = env.apiBaseUri.toString();
    if (base.endsWith('/api/v1')) {
      return base;
    }
    return '$base/api/v1';
  }

  static Dio create({
    required AppEnv env,
    required String Function() readLanguageCode,
    required AuthTokenDelegate tokenDelegate,
    HttpClientAdapter? adapterOverride,
    String Function()? requestIdGenerator,
    Future<void> Function(Duration delay)? retryDelayFn,
  }) {
    final dio = Dio(
      BaseOptions(
        baseUrl: buildApiV1BaseUrl(env),
        connectTimeout: connectTimeout,
        sendTimeout: sendTimeout,
        receiveTimeout: receiveTimeout,
        headers: const <String, Object>{
          ApiHeaders.accept: ApiHeaders.jsonMediaType,
        },
      ),
    );

    if (adapterOverride != null) {
      dio.httpClientAdapter = adapterOverride;
    } else {
      configurePlatformHttpClientAdapter(dio);
    }

    dio.interceptors.addAll(<Interceptor>[
      RequestContextInterceptor(
        readLanguageCode: readLanguageCode,
        requestIdGenerator: requestIdGenerator,
      ),
      AuthInterceptor(retryDio: dio, tokenDelegate: tokenDelegate),
      RetryInterceptor(dio: dio, delayFn: retryDelayFn),
      const ErrorInterceptor(),
    ]);

    return dio;
  }
}

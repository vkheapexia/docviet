import 'package:dio/dio.dart';
import 'package:docviet_frontend/core/config/app_config_providers.dart';
import 'package:docviet_frontend/core/config/locale_controller.dart';
import 'package:docviet_frontend/core/network/auth_token_delegate.dart';
import 'package:docviet_frontend/core/network/dio_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'network_providers.g.dart';

/// Provides the in-memory token delegate consumed by `AuthInterceptor`.
///
/// Overridden in `bootstrap` with `AuthTokenDelegateImpl` so `core/network`
/// remains decoupled from `features/auth`.
@Riverpod(keepAlive: true)
AuthTokenDelegate authTokenDelegate(Ref ref) => const NoopAuthTokenDelegate();

/// Dedicated [Dio] client for cookie-based auth endpoints (`/auth/refresh`,
/// `/auth/logout`) without `AuthInterceptor` to eliminate circular dependencies.
@Riverpod(keepAlive: true)
Dio authDioClient(Ref ref) {
  final env = ref.watch(appEnvProvider);

  final dio = DioClientFactory.create(
    env: env,
    readLanguageCode: () => ref.read(localeControllerProvider).languageCode,
    tokenDelegate: const NoopAuthTokenDelegate(),
  );

  ref.onDispose(dio.close);
  return dio;
}

/// Application-wide [Dio] client configured for DocViet's `/api/v1` contract.
@Riverpod(keepAlive: true)
Dio dioClient(Ref ref) {
  final env = ref.watch(appEnvProvider);
  final tokenDelegate = ref.watch(authTokenDelegateProvider);

  final dio = DioClientFactory.create(
    env: env,
    readLanguageCode: () => ref.read(localeControllerProvider).languageCode,
    tokenDelegate: tokenDelegate,
  );

  ref.onDispose(dio.close);
  return dio;
}

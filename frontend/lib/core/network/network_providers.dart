import 'package:dio/dio.dart';
import 'package:docviet_frontend/core/config/app_config_providers.dart';
import 'package:docviet_frontend/core/config/locale_controller.dart';
import 'package:docviet_frontend/core/network/auth_token_delegate.dart';
import 'package:docviet_frontend/core/network/dio_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'network_providers.g.dart';

/// Provides the in-memory token delegate consumed by `AuthInterceptor`.
///
/// Overridden with the OAuth/cookie refresh implementation in DV-013.
@Riverpod(keepAlive: true)
AuthTokenDelegate authTokenDelegate(Ref ref) => const NoopAuthTokenDelegate();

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

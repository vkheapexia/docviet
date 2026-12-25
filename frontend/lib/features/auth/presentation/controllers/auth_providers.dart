import 'package:docviet_frontend/core/auth/in_memory_access_token_store.dart';
import 'package:docviet_frontend/core/auth/refresh_token_storage.dart';
import 'package:docviet_frontend/core/config/app_config_providers.dart';
import 'package:docviet_frontend/core/network/network_providers.dart';
import 'package:docviet_frontend/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:docviet_frontend/features/auth/data/datasources/browser_oauth_launcher.dart';
import 'package:docviet_frontend/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:docviet_frontend/features/auth/domain/repositories/auth_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_providers.g.dart';

@Riverpod(keepAlive: true)
InMemoryAccessTokenStore inMemoryAccessTokenStore(Ref ref) =>
    InMemoryAccessTokenStore();

@Riverpod(keepAlive: true)
RefreshTokenStorage refreshTokenStorage(Ref ref) =>
    PlatformRefreshTokenStorage();

@Riverpod(keepAlive: true)
OAuthRedirectLauncher oauthRedirectLauncher(Ref ref) =>
    const PlatformOAuthRedirectLauncher();

@Riverpod(keepAlive: true)
AuthRemoteDataSource authRemoteDataSource(Ref ref) {
  final env = ref.watch(appEnvProvider);
  final authDio = ref.watch(authDioClientProvider);

  return AuthRemoteDataSource(
    env: env,
    authDio: authDio,
    readApiDio: () => ref.read(dioClientProvider),
  );
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  final remoteDataSource = ref.watch(authRemoteDataSourceProvider);
  return AuthRepositoryImpl(remoteDataSource: remoteDataSource);
}

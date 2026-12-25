import 'package:docviet_frontend/core/auth/in_memory_access_token_store.dart';
import 'package:docviet_frontend/core/auth/refresh_token_storage.dart';
import 'package:docviet_frontend/core/auth/session_controller.dart';
import 'package:docviet_frontend/core/network/auth_token_delegate.dart';
import 'package:docviet_frontend/features/auth/domain/repositories/auth_repository.dart';
import 'package:docviet_frontend/features/auth/presentation/controllers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Connects `AuthInterceptor` to the in-memory JWT store, `HttpOnly` cookie
/// refresh rotation endpoint, and `SessionController`.
final class AuthTokenDelegateImpl implements AuthTokenDelegate {
  const AuthTokenDelegateImpl({
    required InMemoryAccessTokenStore tokenStore,
    required RefreshTokenStorage refreshTokenStorage,
    required AuthRepository authRepository,
    required SessionController Function() readSessionController,
  }) : _tokenStore = tokenStore,
       _refreshTokenStorage = refreshTokenStorage,
       _authRepository = authRepository,
       _readSessionController = readSessionController;

  final InMemoryAccessTokenStore _tokenStore;
  final RefreshTokenStorage _refreshTokenStorage;
  final AuthRepository _authRepository;
  final SessionController Function() _readSessionController;

  @override
  String? readAccessToken() => _tokenStore.read();

  @override
  Future<String?> refreshAccessToken() async {
    final result = await _authRepository.refreshSession();
    return result.fold<String?>(
      onSuccess: (session) {
        _tokenStore.write(session.accessToken);
        _readSessionController().signIn(
          userId: session.user.id,
          displayName: session.user.displayName,
          role: session.user.primaryRole,
          email: session.user.email,
          avatarUrl: session.user.avatarUrl,
          ageConfirmed: session.user.ageConfirmed,
        );
        return session.accessToken;
      },
      onFailure: (_) => null,
    );
  }

  @override
  Future<void> onSessionExpired() async {
    _tokenStore.clear();
    await _refreshTokenStorage.clear();
    _readSessionController().signOut();
  }
}

/// Factory for overriding `authTokenDelegateProvider` at the composition root.
AuthTokenDelegate buildDocVietAuthTokenDelegate(Ref ref) {
  return AuthTokenDelegateImpl(
    tokenStore: ref.watch(inMemoryAccessTokenStoreProvider),
    refreshTokenStorage: ref.watch(refreshTokenStorageProvider),
    authRepository: ref.watch(authRepositoryProvider),
    readSessionController: () => ref.read(sessionControllerProvider.notifier),
  );
}

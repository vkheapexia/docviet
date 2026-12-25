// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(inMemoryAccessTokenStore)
final inMemoryAccessTokenStoreProvider = InMemoryAccessTokenStoreProvider._();

final class InMemoryAccessTokenStoreProvider
    extends
        $FunctionalProvider<
          InMemoryAccessTokenStore,
          InMemoryAccessTokenStore,
          InMemoryAccessTokenStore
        >
    with $Provider<InMemoryAccessTokenStore> {
  InMemoryAccessTokenStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inMemoryAccessTokenStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inMemoryAccessTokenStoreHash();

  @$internal
  @override
  $ProviderElement<InMemoryAccessTokenStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  InMemoryAccessTokenStore create(Ref ref) {
    return inMemoryAccessTokenStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InMemoryAccessTokenStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InMemoryAccessTokenStore>(value),
    );
  }
}

String _$inMemoryAccessTokenStoreHash() =>
    r'd25b2f96dc3661f550da9a50ec31e9bc803112cd';

@ProviderFor(refreshTokenStorage)
final refreshTokenStorageProvider = RefreshTokenStorageProvider._();

final class RefreshTokenStorageProvider
    extends
        $FunctionalProvider<
          RefreshTokenStorage,
          RefreshTokenStorage,
          RefreshTokenStorage
        >
    with $Provider<RefreshTokenStorage> {
  RefreshTokenStorageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'refreshTokenStorageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$refreshTokenStorageHash();

  @$internal
  @override
  $ProviderElement<RefreshTokenStorage> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RefreshTokenStorage create(Ref ref) {
    return refreshTokenStorage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RefreshTokenStorage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RefreshTokenStorage>(value),
    );
  }
}

String _$refreshTokenStorageHash() =>
    r'e0182b94d6a56f49312efd564362f3d7cf7bfd0f';

@ProviderFor(oauthRedirectLauncher)
final oauthRedirectLauncherProvider = OauthRedirectLauncherProvider._();

final class OauthRedirectLauncherProvider
    extends
        $FunctionalProvider<
          OAuthRedirectLauncher,
          OAuthRedirectLauncher,
          OAuthRedirectLauncher
        >
    with $Provider<OAuthRedirectLauncher> {
  OauthRedirectLauncherProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'oauthRedirectLauncherProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$oauthRedirectLauncherHash();

  @$internal
  @override
  $ProviderElement<OAuthRedirectLauncher> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OAuthRedirectLauncher create(Ref ref) {
    return oauthRedirectLauncher(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OAuthRedirectLauncher value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OAuthRedirectLauncher>(value),
    );
  }
}

String _$oauthRedirectLauncherHash() =>
    r'407e87e77840a94870c79145e6a0f2c39a532288';

@ProviderFor(authRemoteDataSource)
final authRemoteDataSourceProvider = AuthRemoteDataSourceProvider._();

final class AuthRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          AuthRemoteDataSource,
          AuthRemoteDataSource,
          AuthRemoteDataSource
        >
    with $Provider<AuthRemoteDataSource> {
  AuthRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authRemoteDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<AuthRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AuthRemoteDataSource create(Ref ref) {
    return authRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthRemoteDataSource>(value),
    );
  }
}

String _$authRemoteDataSourceHash() =>
    r'4835925ba30d5c76c5cf0f30b893bc1ad45740b3';

@ProviderFor(authRepository)
final authRepositoryProvider = AuthRepositoryProvider._();

final class AuthRepositoryProvider
    extends $FunctionalProvider<AuthRepository, AuthRepository, AuthRepository>
    with $Provider<AuthRepository> {
  AuthRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authRepositoryHash();

  @$internal
  @override
  $ProviderElement<AuthRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthRepository create(Ref ref) {
    return authRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthRepository>(value),
    );
  }
}

String _$authRepositoryHash() => r'e04ee5812fc42b1f50ac7870596bfb914ad2f81a';

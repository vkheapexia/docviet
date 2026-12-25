// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'network_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides the in-memory token delegate consumed by `AuthInterceptor`.
///
/// Overridden in `bootstrap` with `AuthTokenDelegateImpl` so `core/network`
/// remains decoupled from `features/auth`.

@ProviderFor(authTokenDelegate)
final authTokenDelegateProvider = AuthTokenDelegateProvider._();

/// Provides the in-memory token delegate consumed by `AuthInterceptor`.
///
/// Overridden in `bootstrap` with `AuthTokenDelegateImpl` so `core/network`
/// remains decoupled from `features/auth`.

final class AuthTokenDelegateProvider
    extends
        $FunctionalProvider<
          AuthTokenDelegate,
          AuthTokenDelegate,
          AuthTokenDelegate
        >
    with $Provider<AuthTokenDelegate> {
  /// Provides the in-memory token delegate consumed by `AuthInterceptor`.
  ///
  /// Overridden in `bootstrap` with `AuthTokenDelegateImpl` so `core/network`
  /// remains decoupled from `features/auth`.
  AuthTokenDelegateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authTokenDelegateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authTokenDelegateHash();

  @$internal
  @override
  $ProviderElement<AuthTokenDelegate> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AuthTokenDelegate create(Ref ref) {
    return authTokenDelegate(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthTokenDelegate value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthTokenDelegate>(value),
    );
  }
}

String _$authTokenDelegateHash() => r'0e408f772836d24d1dc11c3370ed1959502685bb';

/// Dedicated [Dio] client for cookie-based auth endpoints (`/auth/refresh`,
/// `/auth/logout`) without `AuthInterceptor` to eliminate circular dependencies.

@ProviderFor(authDioClient)
final authDioClientProvider = AuthDioClientProvider._();

/// Dedicated [Dio] client for cookie-based auth endpoints (`/auth/refresh`,
/// `/auth/logout`) without `AuthInterceptor` to eliminate circular dependencies.

final class AuthDioClientProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// Dedicated [Dio] client for cookie-based auth endpoints (`/auth/refresh`,
  /// `/auth/logout`) without `AuthInterceptor` to eliminate circular dependencies.
  AuthDioClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authDioClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authDioClientHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return authDioClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$authDioClientHash() => r'ffe5e99516eeea25587742f4dfcca7052d83e8e4';

/// Application-wide [Dio] client configured for DocViet's `/api/v1` contract.

@ProviderFor(dioClient)
final dioClientProvider = DioClientProvider._();

/// Application-wide [Dio] client configured for DocViet's `/api/v1` contract.

final class DioClientProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// Application-wide [Dio] client configured for DocViet's `/api/v1` contract.
  DioClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioClientHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return dioClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$dioClientHash() => r'd85f10d531b30b4681a19588853192d398b9ee74';

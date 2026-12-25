// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Coordinates Google OAuth sign-in redirects, `HttpOnly` cookie session
/// hydration (F5 reload / `/auth/callback`), and server-side logout.

@ProviderFor(AuthController)
final authControllerProvider = AuthControllerProvider._();

/// Coordinates Google OAuth sign-in redirects, `HttpOnly` cookie session
/// hydration (F5 reload / `/auth/callback`), and server-side logout.
final class AuthControllerProvider
    extends $NotifierProvider<AuthController, AuthUiState> {
  /// Coordinates Google OAuth sign-in redirects, `HttpOnly` cookie session
  /// hydration (F5 reload / `/auth/callback`), and server-side logout.
  AuthControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authControllerHash();

  @$internal
  @override
  AuthController create() => AuthController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthUiState>(value),
    );
  }
}

String _$authControllerHash() => r'2825fecd8f33603b4a5018ffdee12a513ec56dd7';

/// Coordinates Google OAuth sign-in redirects, `HttpOnly` cookie session
/// hydration (F5 reload / `/auth/callback`), and server-side logout.

abstract class _$AuthController extends $Notifier<AuthUiState> {
  AuthUiState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AuthUiState, AuthUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AuthUiState, AuthUiState>,
              AuthUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

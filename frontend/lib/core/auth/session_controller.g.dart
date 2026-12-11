// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Manages the active user session strictly in memory.
///
/// Full Google/Facebook OAuth token exchange & HttpOnly refresh cookie
/// lifecycle are integrated in DV-012 / DV-013.

@ProviderFor(SessionController)
final sessionControllerProvider = SessionControllerProvider._();

/// Manages the active user session strictly in memory.
///
/// Full Google/Facebook OAuth token exchange & HttpOnly refresh cookie
/// lifecycle are integrated in DV-012 / DV-013.
final class SessionControllerProvider
    extends $NotifierProvider<SessionController, UserSession> {
  /// Manages the active user session strictly in memory.
  ///
  /// Full Google/Facebook OAuth token exchange & HttpOnly refresh cookie
  /// lifecycle are integrated in DV-012 / DV-013.
  SessionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionControllerHash();

  @$internal
  @override
  SessionController create() => SessionController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UserSession value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UserSession>(value),
    );
  }
}

String _$sessionControllerHash() => r'fcd1e48d3922e30b4d9e1645b185da6c6930b9f4';

/// Manages the active user session strictly in memory.
///
/// Full Google/Facebook OAuth token exchange & HttpOnly refresh cookie
/// lifecycle are integrated in DV-012 / DV-013.

abstract class _$SessionController extends $Notifier<UserSession> {
  UserSession build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<UserSession, UserSession>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<UserSession, UserSession>,
              UserSession,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

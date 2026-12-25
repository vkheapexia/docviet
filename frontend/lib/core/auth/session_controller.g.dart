// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Manages the active user session strictly in memory.

@ProviderFor(SessionController)
final sessionControllerProvider = SessionControllerProvider._();

/// Manages the active user session strictly in memory.
final class SessionControllerProvider
    extends $NotifierProvider<SessionController, UserSession> {
  /// Manages the active user session strictly in memory.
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

String _$sessionControllerHash() => r'73e8a69c48afc72764ada1b46da29e50447b3a9f';

/// Manages the active user session strictly in memory.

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

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locale_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Manages the active application [Locale] in memory (synced with user Profile
/// preferences in Phase 1 / DV-057).

@ProviderFor(LocaleController)
final localeControllerProvider = LocaleControllerProvider._();

/// Manages the active application [Locale] in memory (synced with user Profile
/// preferences in Phase 1 / DV-057).
final class LocaleControllerProvider
    extends $NotifierProvider<LocaleController, Locale> {
  /// Manages the active application [Locale] in memory (synced with user Profile
  /// preferences in Phase 1 / DV-057).
  LocaleControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localeControllerHash();

  @$internal
  @override
  LocaleController create() => LocaleController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Locale value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Locale>(value),
    );
  }
}

String _$localeControllerHash() => r'56faaf9a5dcb7b908c0a9856f62f14e0ffa1d314';

/// Manages the active application [Locale] in memory (synced with user Profile
/// preferences in Phase 1 / DV-057).

abstract class _$LocaleController extends $Notifier<Locale> {
  Locale build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Locale, Locale>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Locale, Locale>,
              Locale,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

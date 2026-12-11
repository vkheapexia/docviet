// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Application [GoRouter] configured with role and feature-flag guards.
///
/// Uses a [ChangeNotifier] bridge so session or flag transitions trigger
/// `redirect` re-evaluation without recreating the router instance.

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// Application [GoRouter] configured with role and feature-flag guards.
///
/// Uses a [ChangeNotifier] bridge so session or flag transitions trigger
/// `redirect` re-evaluation without recreating the router instance.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Application [GoRouter] configured with role and feature-flag guards.
  ///
  /// Uses a [ChangeNotifier] bridge so session or flag transitions trigger
  /// `redirect` re-evaluation without recreating the router instance.
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'0bfaf1d7cd32778f972a80f20024b4ec1454f0c3';

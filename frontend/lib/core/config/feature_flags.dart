import 'package:flutter/foundation.dart';

/// Public compile-time feature flags passed via `--dart-define-from-file`.
///
/// All Phase 2-3 capabilities default to `false` in MVP (Phase 0-1).
@immutable
final class FeatureFlags {
  const FeatureFlags({
    this.vipReader = false,
    this.creatorPackage = false,
    this.live = false,
    this.store = false,
  });

  const FeatureFlags._raw({
    required this.vipReader,
    required this.creatorPackage,
    required this.live,
    required this.store,
  });

  /// Reads feature flags from compile-time `--dart-define` values.
  factory FeatureFlags.fromEnvironment() {
    return const FeatureFlags._raw(
      vipReader: bool.fromEnvironment('FEATURE_VIP_READER'),
      creatorPackage: bool.fromEnvironment('FEATURE_CREATOR_PACKAGE'),
      live: bool.fromEnvironment('FEATURE_LIVE'),
      store: bool.fromEnvironment('FEATURE_STORE'),
    );
  }

  final bool vipReader;
  final bool creatorPackage;
  final bool live;
  final bool store;

  FeatureFlags copyWith({
    bool? vipReader,
    bool? creatorPackage,
    bool? live,
    bool? store,
  }) {
    return FeatureFlags(
      vipReader: vipReader ?? this.vipReader,
      creatorPackage: creatorPackage ?? this.creatorPackage,
      live: live ?? this.live,
      store: store ?? this.store,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is FeatureFlags &&
            other.vipReader == vipReader &&
            other.creatorPackage == creatorPackage &&
            other.live == live &&
            other.store == store);
  }

  @override
  int get hashCode => Object.hash(vipReader, creatorPackage, live, store);
}

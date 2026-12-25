import 'package:docviet_frontend/core/config/app_env.dart';
import 'package:docviet_frontend/core/config/feature_flags.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FeatureFlags', () {
    test('defaults disable all Phase 2-3 features in MVP', () {
      const flags = FeatureFlags();

      expect(flags.vipReader, isFalse);
      expect(flags.creatorPackage, isFalse);
      expect(flags.live, isFalse);
      expect(flags.store, isFalse);
    });

    test('fromEnvironment defaults to false when defines are absent', () {
      final flags = FeatureFlags.fromEnvironment();

      expect(flags, equals(const FeatureFlags()));
    });

    test('copyWith overrides only targeted flags', () {
      const base = FeatureFlags();
      final updated = base.copyWith(vipReader: true, live: true);

      expect(updated.vipReader, isTrue);
      expect(updated.live, isTrue);
      expect(updated.creatorPackage, isFalse);
      expect(updated.store, isFalse);
    });
  });

  group('AppEnv', () {
    test('fromEnvironment provides local default API base URL', () {
      final env = AppEnv.fromEnvironment();

      expect(env.apiBaseUri, equals(Uri.parse('http://localhost:5000')));
      expect(env.features, equals(const FeatureFlags()));
    });

    test('apiBaseUri trims trailing slash and surrounding whitespace', () {
      const env = AppEnv(
        apiBaseUrl: '  https://api.docviet.domain/  ',
        googleOAuthClientId: 'google-client',
        facebookAppId: 'fb-app',
        features: FeatureFlags(),
      );

      expect(env.apiBaseUri, equals(Uri.parse('https://api.docviet.domain')));
    });
  });
}

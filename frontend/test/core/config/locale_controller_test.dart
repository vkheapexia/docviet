import 'dart:ui';

import 'package:docviet_frontend/core/config/locale_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LocaleController', () {
    test('defaults to English (en)', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(
        container.read(localeControllerProvider),
        equals(const Locale('en')),
      );
    });

    test('switches between en and vi and toggles cleanly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(localeControllerProvider.notifier)
          .setLocale(const Locale('vi'));
      expect(
        container.read(localeControllerProvider),
        equals(const Locale('vi')),
      );

      container.read(localeControllerProvider.notifier).toggleLocale();
      expect(
        container.read(localeControllerProvider),
        equals(const Locale('en')),
      );

      container.read(localeControllerProvider.notifier).setLanguageCode('VI');
      expect(
        container.read(localeControllerProvider),
        equals(const Locale('vi')),
      );
    });

    test('normalizes unsupported locales back to English fallback', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container
          .read(localeControllerProvider.notifier)
          .setLocale(const Locale('fr'));

      expect(
        container.read(localeControllerProvider),
        equals(const Locale('en')),
      );
    });
  });
}

import 'dart:ui';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'locale_controller.g.dart';

/// Supported UI locales for DocViet (`en` default, `vi` secondary).
abstract final class SupportedAppLocales {
  static const Locale en = Locale('en');
  static const Locale vi = Locale('vi');

  static const List<Locale> all = <Locale>[en, vi];

  /// Normalizes any incoming [Locale] to a supported DocViet locale, falling
  /// back to [en] when unsupported.
  static Locale normalize(Locale? candidate) {
    if (candidate == null) {
      return en;
    }

    final code = candidate.languageCode.toLowerCase();
    for (final supported in all) {
      if (supported.languageCode == code) {
        return supported;
      }
    }
    return en;
  }
}

/// Manages the active application [Locale] in memory (synced with user Profile
/// preferences in Phase 1 / DV-057).
@Riverpod(keepAlive: true)
class LocaleController extends _$LocaleController {
  @override
  Locale build() => SupportedAppLocales.en;

  void setLocale(Locale locale) {
    final normalized = SupportedAppLocales.normalize(locale);
    if (state != normalized) {
      state = normalized;
    }
  }

  void setLanguageCode(String languageCode) {
    setLocale(Locale(languageCode));
  }

  void toggleLocale() {
    state = state.languageCode == SupportedAppLocales.vi.languageCode
        ? SupportedAppLocales.en
        : SupportedAppLocales.vi;
  }
}

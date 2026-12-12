import 'package:docviet_frontend/app/theme/app_theme.dart';
import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/app/theme/docviet_glass.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppTheme.dark', () {
    final theme = AppTheme.dark();

    test('uses Dark brightness, Pure White Monochrome accent, and tokens', () {
      expect(theme.brightness, equals(Brightness.dark));
      expect(
        theme.scaffoldBackgroundColor,
        equals(DocVietColors.dark.bgCanvas),
      );
      expect(
        theme.colorScheme.primary,
        equals(DocVietColors.dark.accentPrimary),
      );
      expect(DocVietColors.dark.accentPrimary, equals(const Color(0xFFFFFFFF)));

      final glass = theme.extension<DocVietGlass>();
      expect(theme.extension<DocVietColors>(), isNotNull);
      expect(glass, isNotNull);
      expect(glass!.radiusWindow, greaterThan(glass.radiusPlatter));
      expect(glass.radiusPlatter, greaterThan(glass.radiusCard));
      expect(glass.radiusCard, greaterThan(glass.radiusControl));
      expect(glass.concentric(28, 12), equals(16));
      expect(glass.concentric(12, 10), equals(8));
    });

    test('uses concentric superellipse and capsule shapes across theme', () {
      expect(theme.cardTheme.shape, isA<RoundedSuperellipseBorder>());
      expect(theme.dialogTheme.shape, isA<RoundedSuperellipseBorder>());
      expect(theme.bottomSheetTheme.shape, isA<RoundedSuperellipseBorder>());
      expect(theme.snackBarTheme.shape, isA<RoundedSuperellipseBorder>());
      expect(theme.popupMenuTheme.shape, isA<RoundedSuperellipseBorder>());

      expect(theme.chipTheme.shape, isA<StadiumBorder>());
      expect(
        theme.elevatedButtonTheme.style?.shape?.resolve(<WidgetState>{}),
        isA<StadiumBorder>(),
      );
      expect(
        theme.outlinedButtonTheme.style?.shape?.resolve(<WidgetState>{}),
        isA<StadiumBorder>(),
      );
      expect(
        theme.filledButtonTheme.style?.shape?.resolve(<WidgetState>{}),
        isA<StadiumBorder>(),
      );
      expect(
        theme.textButtonTheme.style?.shape?.resolve(<WidgetState>{}),
        isA<StadiumBorder>(),
      );
    });
  });
}

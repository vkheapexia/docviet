import 'package:docviet_frontend/app/theme/app_theme.dart';
import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/app/theme/docviet_glass.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppTheme.dark', () {
    final theme = AppTheme.dark();

    test('uses Dark brightness, dark canvas, and semantic extensions', () {
      expect(theme.brightness, equals(Brightness.dark));
      expect(
        theme.scaffoldBackgroundColor,
        equals(DocVietColors.dark.bgCanvas),
      );
      expect(theme.extension<DocVietColors>(), isNotNull);
      expect(theme.extension<DocVietGlass>(), isNotNull);
    });

    test('enforces strict BorderRadius.zero across component shapes', () {
      void expectSharpShape(ShapeBorder? shape, String label) {
        expect(shape, isA<RoundedRectangleBorder>(), reason: label);
        final rounded = shape! as RoundedRectangleBorder;
        expect(rounded.borderRadius, equals(BorderRadius.zero), reason: label);
      }

      expectSharpShape(theme.cardTheme.shape, 'cardTheme');
      expectSharpShape(theme.dialogTheme.shape, 'dialogTheme');
      expectSharpShape(theme.bottomSheetTheme.shape, 'bottomSheetTheme');
      expectSharpShape(theme.chipTheme.shape, 'chipTheme');
      expectSharpShape(theme.snackBarTheme.shape, 'snackBarTheme');
      expectSharpShape(theme.popupMenuTheme.shape, 'popupMenuTheme');
      expectSharpShape(
        theme.elevatedButtonTheme.style?.shape?.resolve(<WidgetState>{}),
        'elevatedButtonTheme',
      );
      expectSharpShape(
        theme.outlinedButtonTheme.style?.shape?.resolve(<WidgetState>{}),
        'outlinedButtonTheme',
      );
      expectSharpShape(
        theme.filledButtonTheme.style?.shape?.resolve(<WidgetState>{}),
        'filledButtonTheme',
      );
      expectSharpShape(
        theme.textButtonTheme.style?.shape?.resolve(<WidgetState>{}),
        'textButtonTheme',
      );

      final inputBorder = theme.inputDecorationTheme.border;
      expect(inputBorder, isA<OutlineInputBorder>());
      expect(
        (inputBorder! as OutlineInputBorder).borderRadius,
        equals(BorderRadius.zero),
      );

      final tooltipDecoration = theme.tooltipTheme.decoration;
      expect(tooltipDecoration, isA<BoxDecoration>());
      expect(
        (tooltipDecoration! as BoxDecoration).borderRadius,
        equals(BorderRadius.zero),
      );
    });
  });
}

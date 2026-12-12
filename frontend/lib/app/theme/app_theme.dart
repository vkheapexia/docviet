import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/app/theme/docviet_glass.dart';
import 'package:material_ui/material_ui.dart';

/// DocViet theme factory adhering to Apple HIG Liquid Glass & visionOS
/// Pure White Monochrome styling with concentric superellipse geometry.
abstract final class AppTheme {
  static ThemeData dark() {
    const colors = DocVietColors.dark;
    const glass = DocVietGlass.dark;

    final platterShape = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(glass.radiusPlatter),
      side: BorderSide(color: colors.borderSubtle),
    );
    final windowShape = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(glass.radiusWindow),
      side: BorderSide(color: colors.borderSubtle),
    );
    const pillShape = StadiumBorder();
    final controlRadius = BorderRadius.circular(glass.radiusControl);

    final colorScheme = ColorScheme.dark(
      primary: colors.accentPrimary,
      onPrimary: colors.onAccentPrimary,
      secondary: colors.textPrimary,
      onSecondary: colors.onAccentPrimary,
      error: colors.semanticDanger,
      onError: colors.textPrimary,
      surface: glass.solidFallbackTop,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.borderSubtle,
      outlineVariant: colors.borderRecessed,
    );

    final baseTextTheme = ThemeData.dark(useMaterial3: true).textTheme.apply(
      bodyColor: colors.textPrimary,
      displayColor: colors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.bgCanvas,
      canvasColor: colors.bgCanvas,
      textTheme: baseTextTheme.copyWith(
        headlineMedium: baseTextTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.6,
          height: 1.15,
        ),
        headlineSmall: baseTextTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          height: 1.2,
        ),
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.25,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w500,
          letterSpacing: -0.1,
        ),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(
          color: colors.textSecondary,
          height: 1.45,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          color: colors.textSecondary,
          height: 1.45,
        ),
        labelLarge: baseTextTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: colors.platterElevated,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: platterShape,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: glass.solidFallbackTop,
        elevation: 0,
        shape: windowShape,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: glass.solidFallbackTop,
        elevation: 0,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(glass.radiusWindow),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.controlFill,
        selectedColor: colors.accentPrimary,
        side: BorderSide(color: colors.borderSubtle),
        shape: pillShape,
        labelStyle: TextStyle(color: colors.textPrimary),
        secondaryLabelStyle: TextStyle(color: colors.onAccentPrimary),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: glass.solidFallbackTop,
        contentTextStyle: TextStyle(color: colors.textPrimary),
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(glass.radiusCard),
          side: BorderSide(color: colors.borderSubtle),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: glass.solidFallbackTop,
        elevation: 0,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(glass.radiusCard),
          side: BorderSide(color: colors.borderSubtle),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        textStyle: TextStyle(color: colors.textPrimary, fontSize: 12),
        decoration: ShapeDecoration(
          color: glass.solidFallbackTop.withValues(alpha: 0.94),
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: colors.borderSubtle),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: pillShape,
          elevation: 0,
          minimumSize: const Size(44, 44),
          backgroundColor: colors.accentPrimary,
          foregroundColor: colors.onAccentPrimary,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: pillShape,
          minimumSize: const Size(44, 44),
          foregroundColor: colors.textPrimary,
          side: BorderSide(color: colors.borderSubtle),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: pillShape,
          minimumSize: const Size(44, 44),
          backgroundColor: colors.accentPrimary,
          foregroundColor: colors.onAccentPrimary,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: pillShape,
          minimumSize: const Size(44, 44),
          foregroundColor: colors.textPrimary,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: const CircleBorder(),
          minimumSize: const Size(44, 44),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.platterRecessed,
        hintStyle: TextStyle(color: colors.textMuted),
        labelStyle: TextStyle(color: colors.textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: colors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: colors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(
            color: colors.accentPrimary.withValues(alpha: 0.72),
            width: 1.25,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: colors.semanticDanger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: colors.semanticDanger, width: 1.25),
        ),
      ),
      extensions: const <ThemeExtension<dynamic>>[colors, glass],
    );
  }
}

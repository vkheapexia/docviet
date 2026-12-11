import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/app/theme/docviet_glass.dart';
import 'package:material_ui/material_ui.dart';

/// DocViet theme factory enforcing Dark-first styling and strict 0px corners.
abstract final class AppTheme {
  static const RoundedRectangleBorder sharpShape = RoundedRectangleBorder();

  static ThemeData dark() {
    const colors = DocVietColors.dark;
    const glass = DocVietGlass.dark;

    final colorScheme = ColorScheme.dark(
      primary: colors.neonPrimary,
      onPrimary: colors.bgCanvas,
      secondary: colors.neonSecondary,
      onSecondary: colors.textPrimary,
      error: colors.neonDanger,
      onError: colors.textPrimary,
      surface: colors.bgSurface,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.borderSubtle,
      outlineVariant: colors.borderSubtle,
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
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        labelLarge: baseTextTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: sharpShape,
      ),
      cardTheme: CardThemeData(
        color: colors.bgSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.borderSubtle),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.bgSurfaceElevated,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.neonPrimary.withValues(alpha: 0.5)),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.bgSurfaceElevated,
        elevation: 0,
        shape: sharpShape,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.bgSurface,
        selectedColor: colors.neonPrimary.withValues(alpha: 0.16),
        side: BorderSide(color: colors.borderSubtle),
        shape: sharpShape,
        labelStyle: TextStyle(color: colors.textPrimary),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.bgSurfaceElevated,
        contentTextStyle: TextStyle(color: colors.textPrimary),
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.neonPrimary.withValues(alpha: 0.6)),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.bgSurfaceElevated,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colors.borderSubtle),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        textStyle: TextStyle(color: colors.textPrimary, fontSize: 12),
        decoration: BoxDecoration(
          color: colors.bgSurfaceElevated.withValues(alpha: 0.94),
          border: Border.fromBorderSide(
            BorderSide(color: colors.neonPrimary.withValues(alpha: 0.45)),
          ),
          borderRadius: BorderRadius.zero,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: sharpShape,
          elevation: 0,
          minimumSize: const Size(44, 44),
          backgroundColor: colors.neonPrimary,
          foregroundColor: colors.bgCanvas,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: sharpShape,
          minimumSize: const Size(44, 44),
          foregroundColor: colors.textPrimary,
          side: BorderSide(color: colors.borderSubtle),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: sharpShape,
          minimumSize: const Size(44, 44),
          backgroundColor: colors.neonPrimary,
          foregroundColor: colors.bgCanvas,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: sharpShape,
          minimumSize: const Size(44, 44),
          foregroundColor: colors.neonPrimary,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: sharpShape,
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
        fillColor: colors.bgSurface,
        hintStyle: TextStyle(color: colors.textSecondary),
        labelStyle: TextStyle(color: colors.textSecondary),
        border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: colors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: colors.neonPrimary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: colors.neonDanger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: colors.neonDanger, width: 1.5),
        ),
      ),
      extensions: const <ThemeExtension<dynamic>>[colors, glass],
    );
  }
}

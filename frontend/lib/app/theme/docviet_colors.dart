import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for DocViet's Dark · Liquid Glass · Neon design system.
@immutable
final class DocVietColors extends ThemeExtension<DocVietColors> {
  const DocVietColors({
    required this.bgCanvas,
    required this.bgSurface,
    required this.bgSurfaceElevated,
    required this.borderSubtle,
    required this.neonPrimary,
    required this.neonSecondary,
    required this.neonDanger,
    required this.neonSuccess,
    required this.textPrimary,
    required this.textSecondary,
    required this.ambientCyan,
    required this.ambientViolet,
  });

  static const DocVietColors dark = DocVietColors(
    bgCanvas: Color(0xFF06070B),
    bgSurface: Color(0xFF0D1018),
    bgSurfaceElevated: Color(0xFF131826),
    borderSubtle: Color(0x1FFFFFFF),
    neonPrimary: Color(0xFF00F0FF),
    neonSecondary: Color(0xFFC04BFF),
    neonDanger: Color(0xFFFF2E63),
    neonSuccess: Color(0xFF00F59B),
    textPrimary: Color(0xFFF4F6FB),
    textSecondary: Color(0xFF94A0B8),
    ambientCyan: Color(0x1F00F0FF),
    ambientViolet: Color(0x1CC04BFF),
  );

  final Color bgCanvas;
  final Color bgSurface;
  final Color bgSurfaceElevated;
  final Color borderSubtle;
  final Color neonPrimary;
  final Color neonSecondary;
  final Color neonDanger;
  final Color neonSuccess;
  final Color textPrimary;
  final Color textSecondary;
  final Color ambientCyan;
  final Color ambientViolet;

  @override
  DocVietColors copyWith({
    Color? bgCanvas,
    Color? bgSurface,
    Color? bgSurfaceElevated,
    Color? borderSubtle,
    Color? neonPrimary,
    Color? neonSecondary,
    Color? neonDanger,
    Color? neonSuccess,
    Color? textPrimary,
    Color? textSecondary,
    Color? ambientCyan,
    Color? ambientViolet,
  }) {
    return DocVietColors(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      bgSurface: bgSurface ?? this.bgSurface,
      bgSurfaceElevated: bgSurfaceElevated ?? this.bgSurfaceElevated,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      neonPrimary: neonPrimary ?? this.neonPrimary,
      neonSecondary: neonSecondary ?? this.neonSecondary,
      neonDanger: neonDanger ?? this.neonDanger,
      neonSuccess: neonSuccess ?? this.neonSuccess,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      ambientCyan: ambientCyan ?? this.ambientCyan,
      ambientViolet: ambientViolet ?? this.ambientViolet,
    );
  }

  @override
  DocVietColors lerp(covariant ThemeExtension<DocVietColors>? other, double t) {
    if (other is! DocVietColors) {
      return this;
    }
    return DocVietColors(
      bgCanvas: Color.lerp(bgCanvas, other.bgCanvas, t) ?? bgCanvas,
      bgSurface: Color.lerp(bgSurface, other.bgSurface, t) ?? bgSurface,
      bgSurfaceElevated:
          Color.lerp(bgSurfaceElevated, other.bgSurfaceElevated, t) ??
          bgSurfaceElevated,
      borderSubtle:
          Color.lerp(borderSubtle, other.borderSubtle, t) ?? borderSubtle,
      neonPrimary: Color.lerp(neonPrimary, other.neonPrimary, t) ?? neonPrimary,
      neonSecondary:
          Color.lerp(neonSecondary, other.neonSecondary, t) ?? neonSecondary,
      neonDanger: Color.lerp(neonDanger, other.neonDanger, t) ?? neonDanger,
      neonSuccess: Color.lerp(neonSuccess, other.neonSuccess, t) ?? neonSuccess,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      ambientCyan: Color.lerp(ambientCyan, other.ambientCyan, t) ?? ambientCyan,
      ambientViolet:
          Color.lerp(ambientViolet, other.ambientViolet, t) ?? ambientViolet,
    );
  }
}

/// Convenience accessor for DocViet semantic colors from [BuildContext].
extension DocVietColorsContext on BuildContext {
  DocVietColors get dvColors =>
      Theme.of(this).extension<DocVietColors>() ?? DocVietColors.dark;
}

import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for DocViet's Dark Smoked Liquid Glass &
/// visionOS Pure White Monochrome design system.
@immutable
final class DocVietColors extends ThemeExtension<DocVietColors> {
  const DocVietColors({
    required this.bgCanvas,
    required this.bgReaderCanvas,
    required this.ambientWarm,
    required this.ambientAmber,
    required this.ambientCool,
    required this.accentPrimary,
    required this.onAccentPrimary,
    required this.platterElevated,
    required this.platterRecessed,
    required this.controlFill,
    required this.controlHover,
    required this.borderSubtle,
    required this.borderRecessed,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.semanticSuccess,
    required this.semanticWarning,
    required this.semanticDanger,
  });

  static const DocVietColors dark = DocVietColors(
    bgCanvas: Color(0xFF0B0A09),
    bgReaderCanvas: Color(0xFF0A0A0B),
    ambientWarm: Color(0x47D48C4E),
    ambientAmber: Color(0x388F5528),
    ambientCool: Color(0x3D233348),
    accentPrimary: Color(0xFFFFFFFF),
    onAccentPrimary: Color(0xFF0E0D0C),
    platterElevated: Color(0x17FFFFFF),
    platterRecessed: Color(0x47000000),
    controlFill: Color(0x21FFFFFF),
    controlHover: Color(0x36FFFFFF),
    borderSubtle: Color(0x1CFFFFFF),
    borderRecessed: Color(0x12FFFFFF),
    textPrimary: Color(0xF2FFFFFF),
    textSecondary: Color(0xA3FFFFFF),
    textMuted: Color(0x6BFFFFFF),
    semanticSuccess: Color(0xFF4ADE80),
    semanticWarning: Color(0xFFFBBF24),
    semanticDanger: Color(0xFFFF5C77),
  );

  final Color bgCanvas;
  final Color bgReaderCanvas;
  final Color ambientWarm;
  final Color ambientAmber;
  final Color ambientCool;
  final Color accentPrimary;
  final Color onAccentPrimary;
  final Color platterElevated;
  final Color platterRecessed;
  final Color controlFill;
  final Color controlHover;
  final Color borderSubtle;
  final Color borderRecessed;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color semanticSuccess;
  final Color semanticWarning;
  final Color semanticDanger;

  @override
  DocVietColors copyWith({
    Color? bgCanvas,
    Color? bgReaderCanvas,
    Color? ambientWarm,
    Color? ambientAmber,
    Color? ambientCool,
    Color? accentPrimary,
    Color? onAccentPrimary,
    Color? platterElevated,
    Color? platterRecessed,
    Color? controlFill,
    Color? controlHover,
    Color? borderSubtle,
    Color? borderRecessed,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? semanticSuccess,
    Color? semanticWarning,
    Color? semanticDanger,
  }) {
    return DocVietColors(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      bgReaderCanvas: bgReaderCanvas ?? this.bgReaderCanvas,
      ambientWarm: ambientWarm ?? this.ambientWarm,
      ambientAmber: ambientAmber ?? this.ambientAmber,
      ambientCool: ambientCool ?? this.ambientCool,
      accentPrimary: accentPrimary ?? this.accentPrimary,
      onAccentPrimary: onAccentPrimary ?? this.onAccentPrimary,
      platterElevated: platterElevated ?? this.platterElevated,
      platterRecessed: platterRecessed ?? this.platterRecessed,
      controlFill: controlFill ?? this.controlFill,
      controlHover: controlHover ?? this.controlHover,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderRecessed: borderRecessed ?? this.borderRecessed,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      semanticSuccess: semanticSuccess ?? this.semanticSuccess,
      semanticWarning: semanticWarning ?? this.semanticWarning,
      semanticDanger: semanticDanger ?? this.semanticDanger,
    );
  }

  @override
  DocVietColors lerp(covariant ThemeExtension<DocVietColors>? other, double t) {
    if (other is! DocVietColors) {
      return this;
    }
    return DocVietColors(
      bgCanvas: Color.lerp(bgCanvas, other.bgCanvas, t) ?? bgCanvas,
      bgReaderCanvas:
          Color.lerp(bgReaderCanvas, other.bgReaderCanvas, t) ?? bgReaderCanvas,
      ambientWarm: Color.lerp(ambientWarm, other.ambientWarm, t) ?? ambientWarm,
      ambientAmber:
          Color.lerp(ambientAmber, other.ambientAmber, t) ?? ambientAmber,
      ambientCool: Color.lerp(ambientCool, other.ambientCool, t) ?? ambientCool,
      accentPrimary:
          Color.lerp(accentPrimary, other.accentPrimary, t) ?? accentPrimary,
      onAccentPrimary:
          Color.lerp(onAccentPrimary, other.onAccentPrimary, t) ??
          onAccentPrimary,
      platterElevated:
          Color.lerp(platterElevated, other.platterElevated, t) ??
          platterElevated,
      platterRecessed:
          Color.lerp(platterRecessed, other.platterRecessed, t) ??
          platterRecessed,
      controlFill: Color.lerp(controlFill, other.controlFill, t) ?? controlFill,
      controlHover:
          Color.lerp(controlHover, other.controlHover, t) ?? controlHover,
      borderSubtle:
          Color.lerp(borderSubtle, other.borderSubtle, t) ?? borderSubtle,
      borderRecessed:
          Color.lerp(borderRecessed, other.borderRecessed, t) ?? borderRecessed,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      semanticSuccess:
          Color.lerp(semanticSuccess, other.semanticSuccess, t) ??
          semanticSuccess,
      semanticWarning:
          Color.lerp(semanticWarning, other.semanticWarning, t) ??
          semanticWarning,
      semanticDanger:
          Color.lerp(semanticDanger, other.semanticDanger, t) ?? semanticDanger,
    );
  }
}

/// Convenience accessor for DocViet semantic colors from [BuildContext].
extension DocVietColorsContext on BuildContext {
  DocVietColors get dvColors =>
      Theme.of(this).extension<DocVietColors>() ?? DocVietColors.dark;
}

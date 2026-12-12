import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Physical Liquid Glass & concentric geometry tokens (Apple HIG / visionOS).
@immutable
final class DocVietGlass extends ThemeExtension<DocVietGlass> {
  const DocVietGlass({
    required this.windowBlurSigma,
    required this.ornamentBlurSigma,
    required this.radiusWindow,
    required this.radiusPlatter,
    required this.radiusCard,
    required this.radiusControl,
    required this.radiusPill,
    required this.windowTintTop,
    required this.windowTintBottom,
    required this.ornamentTintTop,
    required this.ornamentTintBottom,
    required this.solidFallbackTop,
    required this.solidFallbackBottom,
    required this.specularTopLeft,
    required this.specularMid,
    required this.specularBottomRight,
    required this.shadowColor,
  });

  static const DocVietGlass dark = DocVietGlass(
    windowBlurSigma: 28,
    ornamentBlurSigma: 24,
    radiusWindow: 28,
    radiusPlatter: 20,
    radiusCard: 16,
    radiusControl: 14,
    radiusPill: 999,
    windowTintTop: Color(0x8A2B2724),
    windowTintBottom: Color(0xA8161413),
    ornamentTintTop: Color(0x9E262321),
    ornamentTintBottom: Color(0xAD181615),
    solidFallbackTop: Color(0xFF23201E),
    solidFallbackBottom: Color(0xFF171514),
    specularTopLeft: Color(0x61FFFFFF),
    specularMid: Color(0x14FFFFFF),
    specularBottomRight: Color(0x2EFFFFFF),
    shadowColor: Color(0x70000000),
  );

  final double windowBlurSigma;
  final double ornamentBlurSigma;
  final double radiusWindow;
  final double radiusPlatter;
  final double radiusCard;
  final double radiusControl;
  final double radiusPill;
  final Color windowTintTop;
  final Color windowTintBottom;
  final Color ornamentTintTop;
  final Color ornamentTintBottom;
  final Color solidFallbackTop;
  final Color solidFallbackBottom;
  final Color specularTopLeft;
  final Color specularMid;
  final Color specularBottomRight;
  final Color shadowColor;

  /// Computes a concentric inner radius: `max(8, outerRadius - padding)`.
  double concentric(double outerRadius, double padding) {
    final candidate = outerRadius - padding;
    return candidate < 8 ? 8 : candidate;
  }

  @override
  DocVietGlass copyWith({
    double? windowBlurSigma,
    double? ornamentBlurSigma,
    double? radiusWindow,
    double? radiusPlatter,
    double? radiusCard,
    double? radiusControl,
    double? radiusPill,
    Color? windowTintTop,
    Color? windowTintBottom,
    Color? ornamentTintTop,
    Color? ornamentTintBottom,
    Color? solidFallbackTop,
    Color? solidFallbackBottom,
    Color? specularTopLeft,
    Color? specularMid,
    Color? specularBottomRight,
    Color? shadowColor,
  }) {
    return DocVietGlass(
      windowBlurSigma: windowBlurSigma ?? this.windowBlurSigma,
      ornamentBlurSigma: ornamentBlurSigma ?? this.ornamentBlurSigma,
      radiusWindow: radiusWindow ?? this.radiusWindow,
      radiusPlatter: radiusPlatter ?? this.radiusPlatter,
      radiusCard: radiusCard ?? this.radiusCard,
      radiusControl: radiusControl ?? this.radiusControl,
      radiusPill: radiusPill ?? this.radiusPill,
      windowTintTop: windowTintTop ?? this.windowTintTop,
      windowTintBottom: windowTintBottom ?? this.windowTintBottom,
      ornamentTintTop: ornamentTintTop ?? this.ornamentTintTop,
      ornamentTintBottom: ornamentTintBottom ?? this.ornamentTintBottom,
      solidFallbackTop: solidFallbackTop ?? this.solidFallbackTop,
      solidFallbackBottom: solidFallbackBottom ?? this.solidFallbackBottom,
      specularTopLeft: specularTopLeft ?? this.specularTopLeft,
      specularMid: specularMid ?? this.specularMid,
      specularBottomRight: specularBottomRight ?? this.specularBottomRight,
      shadowColor: shadowColor ?? this.shadowColor,
    );
  }

  @override
  DocVietGlass lerp(covariant ThemeExtension<DocVietGlass>? other, double t) {
    if (other is! DocVietGlass) {
      return this;
    }
    return DocVietGlass(
      windowBlurSigma:
          lerpDouble(windowBlurSigma, other.windowBlurSigma, t) ??
          windowBlurSigma,
      ornamentBlurSigma:
          lerpDouble(ornamentBlurSigma, other.ornamentBlurSigma, t) ??
          ornamentBlurSigma,
      radiusWindow:
          lerpDouble(radiusWindow, other.radiusWindow, t) ?? radiusWindow,
      radiusPlatter:
          lerpDouble(radiusPlatter, other.radiusPlatter, t) ?? radiusPlatter,
      radiusCard: lerpDouble(radiusCard, other.radiusCard, t) ?? radiusCard,
      radiusControl:
          lerpDouble(radiusControl, other.radiusControl, t) ?? radiusControl,
      radiusPill: lerpDouble(radiusPill, other.radiusPill, t) ?? radiusPill,
      windowTintTop:
          Color.lerp(windowTintTop, other.windowTintTop, t) ?? windowTintTop,
      windowTintBottom:
          Color.lerp(windowTintBottom, other.windowTintBottom, t) ??
          windowTintBottom,
      ornamentTintTop:
          Color.lerp(ornamentTintTop, other.ornamentTintTop, t) ??
          ornamentTintTop,
      ornamentTintBottom:
          Color.lerp(ornamentTintBottom, other.ornamentTintBottom, t) ??
          ornamentTintBottom,
      solidFallbackTop:
          Color.lerp(solidFallbackTop, other.solidFallbackTop, t) ??
          solidFallbackTop,
      solidFallbackBottom:
          Color.lerp(solidFallbackBottom, other.solidFallbackBottom, t) ??
          solidFallbackBottom,
      specularTopLeft:
          Color.lerp(specularTopLeft, other.specularTopLeft, t) ??
          specularTopLeft,
      specularMid: Color.lerp(specularMid, other.specularMid, t) ?? specularMid,
      specularBottomRight:
          Color.lerp(specularBottomRight, other.specularBottomRight, t) ??
          specularBottomRight,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t) ?? shadowColor,
    );
  }
}

/// Convenience accessor for DocViet glass tokens from [BuildContext].
extension DocVietGlassContext on BuildContext {
  DocVietGlass get dvGlass =>
      Theme.of(this).extension<DocVietGlass>() ?? DocVietGlass.dark;
}

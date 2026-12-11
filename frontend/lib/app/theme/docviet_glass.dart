import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Liquid Glass & Spatial surface tokens (blur, specular highlight, glow).
@immutable
final class DocVietGlass extends ThemeExtension<DocVietGlass> {
  const DocVietGlass({
    required this.blurSigma,
    required this.tintStart,
    required this.tintEnd,
    required this.specularEdge,
    required this.idleBorder,
    required this.neonGlowBlur,
    required this.neonGlowAlpha,
  });

  static const DocVietGlass dark = DocVietGlass(
    blurSigma: 16,
    tintStart: Color(0x1FFFFFFF), // ~12% white
    tintEnd: Color(0x0AFFFFFF), // ~4% white
    specularEdge: Color(0x2EFFFFFF), // ~18% white
    idleBorder: Color(0x24FFFFFF), // ~14% white
    neonGlowBlur: 14,
    neonGlowAlpha: 0.30,
  );

  final double blurSigma;
  final Color tintStart;
  final Color tintEnd;
  final Color specularEdge;
  final Color idleBorder;
  final double neonGlowBlur;
  final double neonGlowAlpha;

  @override
  DocVietGlass copyWith({
    double? blurSigma,
    Color? tintStart,
    Color? tintEnd,
    Color? specularEdge,
    Color? idleBorder,
    double? neonGlowBlur,
    double? neonGlowAlpha,
  }) {
    return DocVietGlass(
      blurSigma: blurSigma ?? this.blurSigma,
      tintStart: tintStart ?? this.tintStart,
      tintEnd: tintEnd ?? this.tintEnd,
      specularEdge: specularEdge ?? this.specularEdge,
      idleBorder: idleBorder ?? this.idleBorder,
      neonGlowBlur: neonGlowBlur ?? this.neonGlowBlur,
      neonGlowAlpha: neonGlowAlpha ?? this.neonGlowAlpha,
    );
  }

  @override
  DocVietGlass lerp(covariant ThemeExtension<DocVietGlass>? other, double t) {
    if (other is! DocVietGlass) {
      return this;
    }
    return DocVietGlass(
      blurSigma: lerpDouble(blurSigma, other.blurSigma, t) ?? blurSigma,
      tintStart: Color.lerp(tintStart, other.tintStart, t) ?? tintStart,
      tintEnd: Color.lerp(tintEnd, other.tintEnd, t) ?? tintEnd,
      specularEdge:
          Color.lerp(specularEdge, other.specularEdge, t) ?? specularEdge,
      idleBorder: Color.lerp(idleBorder, other.idleBorder, t) ?? idleBorder,
      neonGlowBlur:
          lerpDouble(neonGlowBlur, other.neonGlowBlur, t) ?? neonGlowBlur,
      neonGlowAlpha:
          lerpDouble(neonGlowAlpha, other.neonGlowAlpha, t) ?? neonGlowAlpha,
    );
  }
}

/// Convenience accessor for DocViet glass tokens from [BuildContext].
extension DocVietGlassContext on BuildContext {
  DocVietGlass get dvGlass =>
      Theme.of(this).extension<DocVietGlass>() ?? DocVietGlass.dark;
}

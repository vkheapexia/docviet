import 'dart:ui';

import 'package:docviet_frontend/app/theme/docviet_glass.dart';
import 'package:material_ui/material_ui.dart';

enum LiquidGlassVariant { window, ornament }

/// Primary outer Liquid Glass surface (Apple HIG / visionOS style).
///
/// Combines continuous superellipse clipping ([ClipRSuperellipse]), Gaussian
/// [BackdropFilter], smoked dark tint gradient, and a directional Fresnel
/// specular rim border.
///
/// Follow the **No Glass on Glass** guideline: use [LiquidGlassSurface] only
/// for top-level spatial windows, detached ornaments, and modal dialogs. Inside
/// a window, use `SpatialPlatter` instead.
class LiquidGlassSurface extends StatelessWidget {
  const LiquidGlassSurface({
    required this.child,
    super.key,
    this.variant = LiquidGlassVariant.window,
    this.borderRadius,
    this.padding = const EdgeInsets.all(20),
    this.reduceTransparency = false,
  });

  /// Creates a pill-shaped floating ornament (top bar, vertical rail, HUD).
  const LiquidGlassSurface.pill({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    this.reduceTransparency = false,
  }) : variant = LiquidGlassVariant.ornament,
       borderRadius = 999;

  final Widget child;
  final LiquidGlassVariant variant;
  final double? borderRadius;
  final EdgeInsetsGeometry padding;
  final bool reduceTransparency;

  @override
  Widget build(BuildContext context) {
    final glass = context.dvGlass;
    final resolvedRadius =
        borderRadius ??
        (variant == LiquidGlassVariant.ornament
            ? glass.radiusPill
            : glass.radiusWindow);
    final blurSigma =
        variant == LiquidGlassVariant.ornament
            ? glass.ornamentBlurSigma
            : glass.windowBlurSigma;

    final tintColors =
        reduceTransparency
            ? <Color>[glass.solidFallbackTop, glass.solidFallbackBottom]
            : variant == LiquidGlassVariant.ornament
            ? <Color>[glass.ornamentTintTop, glass.ornamentTintBottom]
            : <Color>[glass.windowTintTop, glass.windowTintBottom];

    final isPill = resolvedRadius >= 500;
    final radius = BorderRadius.circular(resolvedRadius);

    final innerContent = CustomPaint(
      foregroundPainter: _SpecularRimPainter(
        borderRadius: resolvedRadius,
        isPill: isPill,
        topLeftColor: glass.specularTopLeft,
        midColor: glass.specularMid,
        bottomRightColor: glass.specularBottomRight,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: tintColors,
          ),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );

    final clippedSurface =
        reduceTransparency
            ? ClipRSuperellipse(borderRadius: radius, child: innerContent)
            : ClipRSuperellipse(
              borderRadius: radius,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
                child: innerContent,
              ),
            );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: glass.shadowColor,
            blurRadius: variant == LiquidGlassVariant.ornament ? 28 : 44,
            offset: Offset(0, variant == LiquidGlassVariant.ornament ? 12 : 22),
            spreadRadius: -4,
          ),
        ],
      ),
      child: clippedSurface,
    );
  }
}

final class _SpecularRimPainter extends CustomPainter {
  const _SpecularRimPainter({
    required this.borderRadius,
    required this.isPill,
    required this.topLeftColor,
    required this.midColor,
    required this.bottomRightColor,
  });

  final double borderRadius;
  final bool isPill;
  final Color topLeftColor;
  final Color midColor;
  final Color bottomRightColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }

    const strokeWidth = 1.15;
    final rect = Offset.zero & size;
    final insetRect = rect.deflate(strokeWidth / 2);
    final effectiveRadius =
        isPill
            ? (size.shortestSide / 2)
            : borderRadius.clamp(0.0, size.shortestSide / 2);

    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[topLeftColor, midColor, midColor, bottomRightColor],
            stops: const <double>[0, 0.38, 0.72, 1],
          ).createShader(rect);

    if (isPill) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(insetRect, Radius.circular(effectiveRadius)),
        paint,
      );
    } else {
      canvas.drawRSuperellipse(
        RSuperellipse.fromRectAndRadius(
          insetRect,
          Radius.circular(effectiveRadius),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpecularRimPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.isPill != isPill ||
        oldDelegate.topLeftColor != topLeftColor ||
        oldDelegate.midColor != midColor ||
        oldDelegate.bottomRightColor != bottomRightColor;
  }
}

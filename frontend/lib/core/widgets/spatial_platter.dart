import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/app/theme/docviet_glass.dart';
import 'package:material_ui/material_ui.dart';

enum SpatialPlatterTone {
  /// Subtle frosted translucent elevation (e.g. KPI strip, side cards).
  elevated,

  /// Recessed dark well (e.g. content stage, chart area, scrollable list well).
  recessed,
}

/// Concentric translucent container placed *inside* a `LiquidGlassSurface`.
///
/// Intentionally omits `BackdropFilter` to adhere to Apple HIG's
/// **No Glass on Glass** principle and preserve 60fps on Flutter Web/PWA.
class SpatialPlatter extends StatelessWidget {
  const SpatialPlatter({
    required this.child,
    super.key,
    this.tone = SpatialPlatterTone.elevated,
    this.borderRadius,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final SpatialPlatterTone tone;
  final double? borderRadius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;
    final glass = context.dvGlass;
    final resolvedRadius = borderRadius ?? glass.radiusPlatter;
    final shape = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(resolvedRadius),
      side: BorderSide(
        color:
            tone == SpatialPlatterTone.elevated
                ? colors.borderSubtle
                : colors.borderRecessed,
      ),
    );

    final fillColor =
        tone == SpatialPlatterTone.elevated
            ? colors.platterElevated
            : colors.platterRecessed;

    return DecoratedBox(
      decoration: ShapeDecoration(color: fillColor, shape: shape),
      child: Padding(padding: padding, child: child),
    );
  }
}

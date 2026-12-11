import 'dart:ui';

import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/app/theme/docviet_glass.dart';
import 'package:material_ui/material_ui.dart';

/// Spatial Liquid Glass surface with strict 0px corners and optional neon edge.
///
/// Set [enableBlur] to `false` inside dense scrolling lists/grids to preserve
/// Web/PWA frame rates.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    required this.child,
    super.key,
    this.enableBlur = true,
    this.isActive = false,
    this.neonColor,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final bool enableBlur;
  final bool isActive;
  final Color? neonColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;
    final glass = context.dvGlass;
    final accent = neonColor ?? colors.neonPrimary;
    final borderColor = isActive ? accent : glass.idleBorder;

    final surface = DecoratedBox(
      decoration: BoxDecoration(
        color:
            enableBlur
                ? colors.bgSurface.withValues(alpha: 0.42)
                : colors.bgSurface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.zero,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[glass.tintStart, glass.tintEnd],
        ),
        border: Border.all(color: borderColor, width: isActive ? 1.5 : 1),
        boxShadow:
            isActive
                ? <BoxShadow>[
                  BoxShadow(
                    color: accent.withValues(alpha: glass.neonGlowAlpha),
                    blurRadius: glass.neonGlowBlur,
                  ),
                ]
                : null,
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[glass.specularEdge, Colors.transparent],
                ),
              ),
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );

    if (!enableBlur) {
      return surface;
    }

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: glass.blurSigma,
          sigmaY: glass.blurSigma,
        ),
        child: surface,
      ),
    );
  }
}

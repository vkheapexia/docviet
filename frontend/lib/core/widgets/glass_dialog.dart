import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/core/widgets/liquid_glass_surface.dart';
import 'package:material_ui/material_ui.dart';

/// Spatial Liquid Glass modal dialog with concentric superellipse corners.
class GlassDialog extends StatelessWidget {
  const GlassDialog({
    required this.title,
    required this.content,
    super.key,
    this.actions = const <Widget>[],
    this.maxWidth = 460,
  });

  final String title;
  final Widget content;
  final List<Widget> actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: LiquidGlassSurface(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: 12),
              content,
              if (actions.isNotEmpty) ...<Widget>[
                const SizedBox(height: 22),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10,
                  runSpacing: 10,
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

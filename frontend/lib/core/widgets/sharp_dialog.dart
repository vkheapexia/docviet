import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/core/widgets/glass_panel.dart';
import 'package:material_ui/material_ui.dart';

/// Liquid Glass modal dialog with strict 0px corners and neon border.
class SharpDialog extends StatelessWidget {
  const SharpDialog({
    required this.title,
    required this.content,
    super.key,
    this.actions = const <Widget>[],
    this.neonColor,
    this.maxWidth = 480,
  });

  final String title;
  final Widget content;
  final List<Widget> actions;
  final Color? neonColor;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      shape: const RoundedRectangleBorder(),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: GlassPanel(
          isActive: true,
          neonColor: neonColor ?? colors.neonPrimary,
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
                const SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 12,
                  runSpacing: 12,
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

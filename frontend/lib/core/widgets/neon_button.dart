import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/app/theme/docviet_glass.dart';
import 'package:material_ui/material_ui.dart';

enum NeonButtonVariant { primary, secondary, danger, ghost }

/// Sharp 0px interactive CTA with animated neon edge on hover and focus.
class NeonButton extends StatefulWidget {
  const NeonButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.variant = NeonButtonVariant.primary,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final NeonButtonVariant variant;
  final bool expand;

  @override
  State<NeonButton> createState() => _NeonButtonState();
}

class _NeonButtonState extends State<NeonButton> {
  bool _isHovered = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;
    final glass = context.dvGlass;
    final isEnabled = widget.onPressed != null;
    final isHighlighted = isEnabled && (_isHovered || _isFocused);

    final accent = switch (widget.variant) {
      NeonButtonVariant.primary => colors.neonPrimary,
      NeonButtonVariant.secondary => colors.neonSecondary,
      NeonButtonVariant.danger => colors.neonDanger,
      NeonButtonVariant.ghost => colors.neonPrimary,
    };

    final fillColor = switch (widget.variant) {
      NeonButtonVariant.ghost =>
        isHighlighted
            ? accent.withValues(alpha: 0.14)
            : colors.bgSurface.withValues(alpha: 0.55),
      _ =>
        isHighlighted
            ? accent.withValues(alpha: 0.24)
            : accent.withValues(alpha: 0.12),
    };

    final borderColor =
        !isEnabled
            ? colors.borderSubtle
            : isHighlighted
            ? accent
            : widget.variant == NeonButtonVariant.ghost
            ? glass.idleBorder
            : accent.withValues(alpha: 0.65);

    final contentColor =
        !isEnabled
            ? colors.textSecondary.withValues(alpha: 0.5)
            : widget.variant == NeonButtonVariant.ghost && !isHighlighted
            ? colors.textPrimary
            : accent;

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: widget.label,
      child: Focus(
        onFocusChange: (focused) => setState(() => _isFocused = focused),
        child: MouseRegion(
          cursor:
              isEnabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: GestureDetector(
            onTap: widget.onPressed,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              width: widget.expand ? double.infinity : null,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.zero,
                border: Border.all(
                  color: borderColor,
                  width: isHighlighted ? 1.5 : 1,
                ),
                boxShadow:
                    isHighlighted
                        ? <BoxShadow>[
                          BoxShadow(
                            color: accent.withValues(
                              alpha: glass.neonGlowAlpha,
                            ),
                            blurRadius: glass.neonGlowBlur,
                          ),
                        ]
                        : null,
              ),
              child: Row(
                mainAxisSize:
                    widget.expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (widget.icon != null) ...<Widget>[
                    Icon(widget.icon, size: 18, color: contentColor),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    widget.label,
                    style: Theme.of(
                      context,
                    ).textTheme.labelLarge?.copyWith(color: contentColor),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

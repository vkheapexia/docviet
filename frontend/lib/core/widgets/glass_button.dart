import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:material_ui/material_ui.dart';

enum GlassButtonVariant {
  /// Pure White Monochrome primary CTA (visionOS active fill).
  primary,

  /// Soft translucent frosted capsule.
  glass,

  /// Borderless ornament-friendly action that illuminates on hover.
  ghost,

  /// Muted semantic danger capsule for destructive/admin actions.
  danger,
}

/// Capsule-shaped interactive button following visionOS Pure White Monochrome.
class GlassButton extends StatefulWidget {
  const GlassButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
    this.variant = GlassButtonVariant.primary,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final GlassButtonVariant variant;
  final bool expand;

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  bool _isHovered = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final isEnabled = widget.onPressed != null;
    final isHighlighted = isEnabled && (_isHovered || _isFocused);

    final (
      background,
      foreground,
      borderColor,
      shadows,
    ) = switch (widget.variant) {
      GlassButtonVariant.primary => (
        isEnabled
            ? (isHighlighted
                  ? colors.accentPrimary
                  : colors.accentPrimary.withValues(alpha: 0.94))
            : colors.controlFill,
        isEnabled ? colors.onAccentPrimary : colors.textMuted,
        Colors.transparent,
        isEnabled && isHighlighted
            ? <BoxShadow>[
                BoxShadow(
                  color: colors.accentPrimary.withValues(alpha: 0.24),
                  blurRadius: 18,
                ),
              ]
            : null,
      ),
      GlassButtonVariant.glass => (
        isHighlighted ? colors.controlHover : colors.controlFill,
        isEnabled ? colors.textPrimary : colors.textMuted,
        isHighlighted
            ? colors.accentPrimary.withValues(alpha: 0.34)
            : colors.borderSubtle,
        null,
      ),
      GlassButtonVariant.ghost => (
        isHighlighted ? colors.controlFill : Colors.transparent,
        isEnabled ? colors.textPrimary : colors.textMuted,
        Colors.transparent,
        null,
      ),
      GlassButtonVariant.danger => (
        isHighlighted
            ? colors.semanticDanger.withValues(alpha: 0.28)
            : colors.semanticDanger.withValues(alpha: 0.16),
        isEnabled ? colors.semanticDanger : colors.textMuted,
        colors.semanticDanger.withValues(alpha: isHighlighted ? 0.55 : 0.3),
        null,
      ),
    };

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: widget.label,
      child: Focus(
        onFocusChange: (focused) => setState(() => _isFocused = focused),
        child: MouseRegion(
          cursor: isEnabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: GestureDetector(
            onTap: widget.onPressed,
            child: AnimatedContainer(
              duration: disableMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              width: widget.expand ? double.infinity : null,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: ShapeDecoration(
                color: background,
                shape: StadiumBorder(side: BorderSide(color: borderColor)),
                shadows: shadows,
              ),
              child: Row(
                mainAxisSize: widget.expand
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (widget.icon != null) ...<Widget>[
                    Icon(widget.icon, size: 18, color: foreground),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: foreground,
                        fontWeight: widget.variant == GlassButtonVariant.primary
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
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

/// Circular visionOS-style icon button for detached ornaments and quick actions.
class GlassIconButton extends StatefulWidget {
  const GlassIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
    this.isActive = false,
    this.filled = false,
    this.size = 46,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool isActive;
  final bool filled;
  final double size;

  @override
  State<GlassIconButton> createState() => _GlassIconButtonState();
}

class _GlassIconButtonState extends State<GlassIconButton> {
  bool _isHovered = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final isEnabled = widget.onPressed != null;
    final isHighlighted = isEnabled && (_isHovered || _isFocused);

    final background = widget.isActive
        ? colors.accentPrimary
        : isHighlighted
        ? colors.controlHover
        : widget.filled
        ? colors.controlFill
        : Colors.transparent;

    final iconColor = widget.isActive
        ? colors.onAccentPrimary
        : isEnabled
        ? (isHighlighted ? colors.textPrimary : colors.textSecondary)
        : colors.textMuted;

    final shadows = widget.isActive
        ? <BoxShadow>[
            BoxShadow(
              color: colors.accentPrimary.withValues(alpha: 0.28),
              blurRadius: 16,
            ),
          ]
        : null;

    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        selected: widget.isActive,
        enabled: isEnabled,
        label: widget.tooltip,
        child: Focus(
          onFocusChange: (focused) => setState(() => _isFocused = focused),
          child: MouseRegion(
            cursor: isEnabled
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: GestureDetector(
              onTap: widget.onPressed,
              child: AnimatedContainer(
                duration: disableMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                width: widget.size,
                height: widget.size,
                decoration: ShapeDecoration(
                  color: background,
                  shape: CircleBorder(
                    side: widget.filled && !widget.isActive
                        ? BorderSide(color: colors.borderSubtle)
                        : BorderSide.none,
                  ),
                  shadows: shadows,
                ),
                alignment: Alignment.center,
                child: Icon(widget.icon, size: 20, color: iconColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

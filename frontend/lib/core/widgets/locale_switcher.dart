import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/core/config/locale_controller.dart';
import 'package:docviet_frontend/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Pure White Monochrome language switcher (`EN` / `VI`) designed to sit inside
/// an existing floating `LiquidGlassSurface` without introducing nested blurs.
class LocaleSwitcher extends ConsumerWidget {
  const LocaleSwitcher({super.key, this.compact = false});

  /// Compact single-pill toggle for narrow mobile bars; full segmented capsule
  /// (`EN | VI`) for desktop floating controls.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;
    final activeLocale = ref.watch(localeControllerProvider);
    final isVi =
        activeLocale.languageCode == SupportedAppLocales.vi.languageCode;

    if (compact) {
      return Tooltip(
        message: l10n.locale_switcher_tooltip,
        child: Semantics(
          button: true,
          label: l10n.locale_switcher_tooltip,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              key: const Key('locale_switcher_compact'),
              onTap: () =>
                  ref.read(localeControllerProvider.notifier).toggleLocale(),
              child: Container(
                constraints: const BoxConstraints(minWidth: 44, minHeight: 40),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: ShapeDecoration(
                  color: colors.controlFill,
                  shape: StadiumBorder(
                    side: BorderSide(color: colors.borderSubtle),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  isVi ? l10n.locale_vi_short : l10n.locale_en_short,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Tooltip(
      message: l10n.locale_switcher_tooltip,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: ShapeDecoration(
          color: colors.controlFill,
          shape: StadiumBorder(side: BorderSide(color: colors.borderSubtle)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _LocaleSegment(
              key: const Key('locale_option_en'),
              label: l10n.locale_en_short,
              semanticLabel: l10n.locale_en_name,
              isActive: !isVi,
              onTap: () => ref
                  .read(localeControllerProvider.notifier)
                  .setLocale(SupportedAppLocales.en),
            ),
            const SizedBox(width: 2),
            _LocaleSegment(
              key: const Key('locale_option_vi'),
              label: l10n.locale_vi_short,
              semanticLabel: l10n.locale_vi_name,
              isActive: isVi,
              onTap: () => ref
                  .read(localeControllerProvider.notifier)
                  .setLocale(SupportedAppLocales.vi),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocaleSegment extends StatefulWidget {
  const _LocaleSegment({
    required this.label,
    required this.semanticLabel,
    required this.isActive,
    required this.onTap,
    super.key,
  });

  final String label;
  final String semanticLabel;
  final bool isActive;
  final VoidCallback onTap;

  @override
  State<_LocaleSegment> createState() => _LocaleSegmentState();
}

class _LocaleSegmentState extends State<_LocaleSegment> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    final background = widget.isActive
        ? colors.accentPrimary
        : _isHovered
        ? colors.controlHover
        : Colors.transparent;
    final foreground = widget.isActive
        ? colors.onAccentPrimary
        : _isHovered
        ? colors.textPrimary
        : colors.textSecondary;

    return Semantics(
      button: true,
      selected: widget.isActive,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: disableMotion
                ? Duration.zero
                : const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: ShapeDecoration(
              color: background,
              shape: const StadiumBorder(),
            ),
            alignment: Alignment.center,
            child: Text(
              widget.label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: foreground,
                fontWeight: widget.isActive ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

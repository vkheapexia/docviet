import 'package:docviet_frontend/app/router/route_guards.dart';
import 'package:docviet_frontend/app/router/route_paths.dart';
import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/app/theme/docviet_glass.dart';
import 'package:docviet_frontend/core/auth/auth_role.dart';
import 'package:docviet_frontend/core/auth/session_controller.dart';
import 'package:docviet_frontend/core/config/app_config_providers.dart';
import 'package:docviet_frontend/core/config/locale_controller.dart';
import 'package:docviet_frontend/core/widgets/app_shell_scaffold.dart';
import 'package:docviet_frontend/core/widgets/glass_button.dart';
import 'package:docviet_frontend/core/widgets/liquid_glass_surface.dart';
import 'package:docviet_frontend/core/widgets/spatial_platter.dart';
import 'package:docviet_frontend/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Full-bleed edge-to-edge DocViet Home skeleton following Apple HIG:
///
/// - The cinematic Hero banner extends behind the floating Liquid Glass
///   sidebar and top toolbar so real optical blur & refraction occur.
/// - The story shelf grid adapts column count fluidly across mobile, laptop,
///   and 1920px+ ultrawide screens (zero dead side voids).
/// - Zero nested `BackdropFilter` widgets inside scrollable content.
class HomeSkeletonPage extends ConsumerWidget {
  const HomeSkeletonPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;
    final glass = context.dvGlass;
    final insets = AppShellInsets.of(context);
    final env = ref.watch(appEnvProvider);
    final session = ref.watch(sessionControllerProvider);
    final locale = ref.watch(localeControllerProvider);

    final hasAnyFlag =
        env.features.vipReader ||
        env.features.creatorPackage ||
        env.features.live ||
        env.features.store;

    final sampleStories = <_StoryPreviewData>[
      _StoryPreviewData(
        title: l10n.home_story_sample_1,
        chapters: 12,
        palette: const <Color>[Color(0xFFF2B857), Color(0xFFC95A3A)],
      ),
      _StoryPreviewData(
        title: l10n.home_story_sample_2,
        chapters: 8,
        palette: const <Color>[Color(0xFF4F6FA8), Color(0xFF1F2B47)],
      ),
      _StoryPreviewData(
        title: l10n.home_story_sample_3,
        chapters: 19,
        palette: const <Color>[Color(0xFF3E8E7E), Color(0xFF1A3A3A)],
      ),
      _StoryPreviewData(
        title: l10n.home_story_sample_4,
        chapters: 6,
        palette: const <Color>[Color(0xFF9F63A8), Color(0xFF37234B)],
      ),
      _StoryPreviewData(
        title: l10n.home_story_sample_5,
        chapters: 15,
        palette: const <Color>[Color(0xFFD96B6B), Color(0xFF5C2232)],
      ),
      _StoryPreviewData(
        title: l10n.home_story_sample_6,
        chapters: 10,
        palette: const <Color>[Color(0xFF6B8EAE), Color(0xFF21303E)],
      ),
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // 1. Edge-to-edge Hero extending cleanly behind floating glass nav.
          _FullBleedHeroBanner(
            contentPadding: insets.contentPadding,
            badge: l10n.home_hero_badge,
            title: l10n.home_hero_title,
            synopsis: l10n.home_hero_synopsis,
            primaryCta: l10n.home_open_stories_cta,
            studioCta: l10n.home_open_studio_cta,
            lockedCta: l10n.home_open_coming_soon_cta,
          ),

          // 2. Adaptive full-width Discovery Story Grid.
          Padding(
            padding: EdgeInsets.fromLTRB(
              insets.contentPadding.left,
              8,
              insets.contentPadding.right,
              insets.contentPadding.bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.home_shelf_weekly_title,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(color: colors.textPrimary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.home_shelf_weekly_subtitle,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    GlassButton(
                      label: l10n.home_see_all_stories,
                      icon: Icons.arrow_forward_rounded,
                      variant: GlassButtonVariant.glass,
                      onPressed: () => context.go(RoutePaths.stories),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = (constraints.maxWidth / 220).floor().clamp(
                      2,
                      6,
                    );
                    const spacing = 18.0;
                    final tileWidth =
                        (constraints.maxWidth - spacing * (columns - 1)) /
                        columns;

                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: sampleStories.map((story) {
                        return SizedBox(
                          width: tileWidth,
                          child: _StoryPreviewCard(
                            title: story.title,
                            meta: l10n.home_story_chapter_meta(story.chapters),
                            palette: story.palette,
                            onTap: () => context.go(RoutePaths.stories),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 36),

                // 3. Understated DV-008 Foundation Diagnostics strip.
                Text(
                  l10n.home_shelf_status_title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                SpatialPlatter(
                  tone: SpatialPlatterTone.recessed,
                  borderRadius: glass.radiusCard,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Wrap(
                    spacing: 32,
                    runSpacing: 14,
                    children: <Widget>[
                      _DiagnosticChip(
                        icon: Icons.verified_user_outlined,
                        label: l10n.common_role_label,
                        value: _localizedRole(l10n, session.role),
                      ),
                      _DiagnosticChip(
                        icon: Icons.cloud_outlined,
                        label: l10n.common_api_base_url_label,
                        value: env.apiBaseUri.toString(),
                      ),
                      _DiagnosticChip(
                        icon: Icons.tune_rounded,
                        label: l10n.common_feature_flags_label,
                        value: hasAnyFlag
                            ? l10n.common_enabled
                            : l10n.common_disabled,
                      ),
                      _DiagnosticChip(
                        icon: Icons.language_rounded,
                        label: l10n.common_language_label,
                        value:
                            locale.languageCode ==
                                SupportedAppLocales.vi.languageCode
                            ? l10n.locale_vi_name
                            : l10n.locale_en_name,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FullBleedHeroBanner extends StatelessWidget {
  const _FullBleedHeroBanner({
    required this.contentPadding,
    required this.badge,
    required this.title,
    required this.synopsis,
    required this.primaryCta,
    required this.studioCta,
    required this.lockedCta,
  });

  final EdgeInsets contentPadding;
  final String badge;
  final String title;
  final String synopsis;
  final String primaryCta;
  final String studioCta;
  final String lockedCta;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;

    return Stack(
      children: <Widget>[
        // Edge-to-edge atmospheric gradient extending underneath floating glass
        // sidebar and top toolbar, fading smoothly into the dark canvas.
        Positioned.fill(
          child: RepaintBoundary(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    const Color(0xFF2E1E14),
                    const Color(0xFF1A1411),
                    colors.bgCanvas,
                  ],
                  stops: const <double>[0, 0.62, 1],
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  Positioned(
                    top: -120,
                    left: -60,
                    width: 680,
                    height: 460,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: <Color>[
                            colors.ambientWarm,
                            colors.ambientAmber.withValues(alpha: 0.14),
                            Colors.transparent,
                          ],
                          stops: const <double>[0, 0.52, 1],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: -80,
                    right: -100,
                    width: 640,
                    height: 480,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: <Color>[
                            const Color(0x47E87A3E),
                            colors.ambientCool,
                            Colors.transparent,
                          ],
                          stops: const <double>[0, 0.45, 1],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            contentPadding.left,
            contentPadding.top + 28,
            contentPadding.right,
            44,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: ShapeDecoration(
                    color: colors.controlFill,
                    shape: StadiumBorder(
                      side: BorderSide(color: colors.borderSubtle),
                    ),
                  ),
                  child: Text(
                    badge,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.8,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  synopsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    GlassButton(
                      label: primaryCta,
                      icon: Icons.play_arrow_rounded,
                      onPressed: () => context.go(RoutePaths.stories),
                    ),
                    GlassButton(
                      label: studioCta,
                      icon: Icons.draw_rounded,
                      variant: GlassButtonVariant.glass,
                      onPressed: () => context.go(RoutePaths.studio),
                    ),
                    GlassButton(
                      label: lockedCta,
                      icon: Icons.lock_outline_rounded,
                      variant: GlassButtonVariant.glass,
                      onPressed: () => context.go(RoutePaths.live),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StoryPreviewCard extends StatefulWidget {
  const _StoryPreviewCard({
    required this.title,
    required this.meta,
    required this.palette,
    required this.onTap,
  });

  final String title;
  final String meta;
  final List<Color> palette;
  final VoidCallback onTap;

  @override
  State<_StoryPreviewCard> createState() => _StoryPreviewCardState();
}

class _StoryPreviewCardState extends State<_StoryPreviewCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;
    final glass = context.dvGlass;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: disableMotion
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          decoration: ShapeDecoration(
            color: _isHovered ? colors.controlFill : colors.platterElevated,
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(glass.radiusCard),
              side: BorderSide(
                color: _isHovered
                    ? colors.accentPrimary.withValues(alpha: 0.28)
                    : colors.borderSubtle,
              ),
            ),
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AspectRatio(
                aspectRatio: 3 / 4,
                child: ClipRSuperellipse(
                  borderRadius: BorderRadius.circular(
                    glass.concentric(glass.radiusCard, 6),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: widget.palette,
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Icon(
                          Icons.auto_stories_rounded,
                          size: 22,
                          color: Colors.white.withValues(alpha: 0.72),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  widget.meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: colors.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiagnosticChip extends StatelessWidget {
  const _DiagnosticChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 17, color: colors.textSecondary),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: colors.textMuted),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: colors.textPrimary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _StoryPreviewData {
  const _StoryPreviewData({
    required this.title,
    required this.chapters,
    required this.palette,
  });

  final String title;
  final int chapters;
  final List<Color> palette;
}

class StoriesSkeletonPage extends StatelessWidget {
  const StoriesSkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SectionSkeletonView(
      icon: Icons.auto_stories_rounded,
      title: l10n.stories_page_title,
      subtitle: l10n.stories_page_subtitle,
    );
  }
}

class ProfileSkeletonPage extends StatelessWidget {
  const ProfileSkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SectionSkeletonView(
      icon: Icons.person_outline_rounded,
      title: l10n.profile_page_title,
      subtitle: l10n.profile_page_subtitle,
    );
  }
}

class StudioSkeletonPage extends StatelessWidget {
  const StudioSkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SectionSkeletonView(
      icon: Icons.draw_rounded,
      title: l10n.studio_page_title,
      subtitle: l10n.studio_page_subtitle,
    );
  }
}

class AdminSkeletonPage extends StatelessWidget {
  const AdminSkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SectionSkeletonView(
      icon: Icons.shield_outlined,
      title: l10n.admin_page_title,
      subtitle: l10n.admin_page_subtitle,
    );
  }
}

class ComingSoonSkeletonPage extends StatelessWidget {
  const ComingSoonSkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SectionSkeletonView(
      icon: Icons.hourglass_top_rounded,
      title: l10n.coming_soon_page_title,
      subtitle: l10n.coming_soon_page_subtitle,
      showHomeButton: true,
    );
  }
}

class NotFoundSkeletonPage extends StatelessWidget {
  const NotFoundSkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SectionSkeletonView(
      icon: Icons.explore_off_rounded,
      title: l10n.not_found_page_title,
      subtitle: l10n.not_found_page_subtitle,
      showHomeButton: true,
    );
  }
}

class LoginSkeletonPage extends ConsumerWidget {
  const LoginSkeletonPage({super.key, this.fromPath});

  final String? fromPath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;
    final glass = context.dvGlass;
    final safeFrom = RouteGuards.sanitizeInternalRedirect(fromPath);
    final sessionController = ref.read(sessionControllerProvider.notifier);

    return Scaffold(
      backgroundColor: colors.bgCanvas,
      body: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: RepaintBoundary(
              child: IgnorePointer(child: AmbientSpatialBackdrop()),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: LiquidGlassSurface(
                    borderRadius: glass.radiusWindow,
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: ShapeDecoration(
                              color: colors.accentPrimary,
                              shape: const CircleBorder(),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.auto_stories_rounded,
                              size: 22,
                              color: colors.onAccentPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          l10n.auth_login_title,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(color: colors.textPrimary),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.auth_login_subtitle,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: colors.textSecondary),
                        ),
                        if (safeFrom != null) ...<Widget>[
                          const SizedBox(height: 16),
                          SpatialPlatter(
                            tone: SpatialPlatterTone.recessed,
                            borderRadius: glass.radiusControl,
                            padding: const EdgeInsets.all(14),
                            child: Text(
                              l10n.auth_login_redirect_notice(safeFrom),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.textPrimary),
                            ),
                          ),
                        ],
                        if (kDebugMode) ...<Widget>[
                          const SizedBox(height: 22),
                          GlassButton(
                            label: l10n.auth_debug_sign_in_reader,
                            expand: true,
                            onPressed: () => sessionController.signIn(
                              userId: 'debug-reader',
                              displayName: l10n.role_reader,
                              role: AuthRole.reader,
                            ),
                          ),
                          const SizedBox(height: 10),
                          GlassButton(
                            label: l10n.auth_debug_sign_in_creator,
                            variant: GlassButtonVariant.glass,
                            expand: true,
                            onPressed: () => sessionController.signIn(
                              userId: 'debug-creator',
                              displayName: l10n.role_creator,
                              role: AuthRole.creator,
                            ),
                          ),
                          const SizedBox(height: 10),
                          GlassButton(
                            label: l10n.auth_debug_sign_in_admin,
                            variant: GlassButtonVariant.danger,
                            expand: true,
                            onPressed: () => sessionController.signIn(
                              userId: 'debug-admin',
                              displayName: l10n.role_admin,
                              role: AuthRole.admin,
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        GlassButton(
                          label: l10n.common_back_home,
                          variant: GlassButtonVariant.ghost,
                          expand: true,
                          onPressed: () => context.go(RoutePaths.home),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionSkeletonView extends StatelessWidget {
  const _SectionSkeletonView({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.showHomeButton = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool showHomeButton;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;
    final glass = context.dvGlass;
    final insets = AppShellInsets.of(context);

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        const Positioned.fill(
          child: RepaintBoundary(
            child: IgnorePointer(child: AmbientSpatialBackdrop()),
          ),
        ),
        SingleChildScrollView(
          padding: insets.contentPadding,
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: SpatialPlatter(
                borderRadius: glass.radiusPlatter,
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 48,
                      height: 48,
                      decoration: ShapeDecoration(
                        color: colors.controlFill,
                        shape: const CircleBorder(),
                      ),
                      alignment: Alignment.center,
                      child: Icon(icon, size: 22, color: colors.textPrimary),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(color: colors.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    if (showHomeButton) ...<Widget>[
                      const SizedBox(height: 22),
                      GlassButton(
                        label: l10n.common_back_home,
                        icon: Icons.arrow_back_rounded,
                        onPressed: () => context.go(RoutePaths.home),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

String _localizedRole(AppLocalizations l10n, AuthRole role) {
  return switch (role) {
    AuthRole.guest => l10n.role_guest,
    AuthRole.reader => l10n.role_reader,
    AuthRole.vipReader => l10n.role_vip_reader,
    AuthRole.creator => l10n.role_creator,
    AuthRole.admin => l10n.role_admin,
  };
}

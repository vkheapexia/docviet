import 'package:docviet_frontend/app/router/route_guards.dart';
import 'package:docviet_frontend/app/router/route_paths.dart';
import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/app/theme/docviet_glass.dart';
import 'package:docviet_frontend/core/auth/auth_role.dart';
import 'package:docviet_frontend/core/auth/session_controller.dart';
import 'package:docviet_frontend/core/auth/user_session.dart';
import 'package:docviet_frontend/core/config/app_config_providers.dart';
import 'package:docviet_frontend/core/config/app_env.dart';
import 'package:docviet_frontend/core/widgets/app_shell_scaffold.dart';
import 'package:docviet_frontend/core/widgets/glass_button.dart';
import 'package:docviet_frontend/core/widgets/liquid_glass_surface.dart';
import 'package:docviet_frontend/core/widgets/spatial_platter.dart';
import 'package:docviet_frontend/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Home skeleton page structured with Spatial Platters inside the primary
/// Liquid Glass window (no nested `BackdropFilter` / No Glass on Glass).
class HomeSkeletonPage extends ConsumerWidget {
  const HomeSkeletonPage({super.key});

  static const double _twoColumnBreakpoint = 860;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final env = ref.watch(appEnvProvider);
    final session = ref.watch(sessionControllerProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _twoColumnBreakpoint;
        final leftColumn = _HomeMainColumn(
          l10n: l10n,
          env: env,
          session: session,
        );
        final rightColumn = _HomeSideColumn(l10n: l10n, session: session);

        return SingleChildScrollView(
          padding: EdgeInsets.all(isWide ? 28 : 18),
          child:
              isWide
                  ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(flex: 13, child: leftColumn),
                      const SizedBox(width: 20),
                      Expanded(flex: 8, child: rightColumn),
                    ],
                  )
                  : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      leftColumn,
                      const SizedBox(height: 18),
                      rightColumn,
                    ],
                  ),
        );
      },
    );
  }
}

class _HomeMainColumn extends StatelessWidget {
  const _HomeMainColumn({
    required this.l10n,
    required this.env,
    required this.session,
  });

  final AppLocalizations l10n;
  final AppEnv env;
  final UserSession session;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;
    final glass = context.dvGlass;
    final hasAnyFlag =
        env.features.vipReader ||
        env.features.creatorPackage ||
        env.features.live ||
        env.features.store;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.home_page_title,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.home_page_subtitle,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 20),
        SpatialPlatter(
          borderRadius: glass.radiusCard,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Wrap(
            spacing: 24,
            runSpacing: 14,
            children: <Widget>[
              _StatMetricItem(
                icon: Icons.verified_user_outlined,
                label: l10n.common_role_label,
                value: _localizedRole(l10n, session.role),
              ),
              _StatMetricItem(
                icon: Icons.cloud_outlined,
                label: l10n.common_api_base_url_label,
                value: env.apiBaseUri.host,
              ),
              _StatMetricItem(
                icon: Icons.tune_rounded,
                label: l10n.common_feature_flags_label,
                value: hasAnyFlag ? l10n.common_enabled : l10n.common_disabled,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                l10n.home_routes_section_title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: colors.textPrimary),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: ShapeDecoration(
                color: colors.platterRecessed,
                shape: StadiumBorder(
                  side: BorderSide(color: colors.borderSubtle),
                ),
              ),
              child: Text(
                env.apiBaseUri.toString(),
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: colors.textSecondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SpatialPlatter(
          tone: SpatialPlatterTone.recessed,
          borderRadius: glass.radiusPlatter,
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.home_spotlight_title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.home_spotlight_subtitle,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
              ),
              const SizedBox(height: 22),
              const _MonochromeDepthWave(),
              const SizedBox(height: 22),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  GlassButton(
                    label: l10n.home_open_stories_cta,
                    icon: Icons.auto_stories_rounded,
                    onPressed: () => context.go(RoutePaths.stories),
                  ),
                  GlassButton(
                    label: l10n.home_open_studio_cta,
                    icon: Icons.draw_rounded,
                    variant: GlassButtonVariant.glass,
                    onPressed: () => context.go(RoutePaths.studio),
                  ),
                  GlassButton(
                    label: l10n.home_open_coming_soon_cta,
                    icon: Icons.lock_outline_rounded,
                    variant: GlassButtonVariant.glass,
                    onPressed: () => context.go(RoutePaths.live),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HomeSideColumn extends StatelessWidget {
  const _HomeSideColumn({required this.l10n, required this.session});

  final AppLocalizations l10n;
  final UserSession session;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;
    final glass = context.dvGlass;
    final roleLabel = _localizedRole(l10n, session.role);
    final displayTitle = session.displayName ?? roleLabel;
    final initial = displayTitle.isEmpty ? 'D' : displayTitle[0].toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SpatialPlatter(
          borderRadius: glass.radiusPlatter,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: <Widget>[
              Container(
                width: 56,
                height: 56,
                decoration: ShapeDecoration(
                  color: colors.controlFill,
                  shape: CircleBorder(
                    side: BorderSide(
                      color: colors.accentPrimary.withValues(alpha: 0.32),
                      width: 1.2,
                    ),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: ShapeDecoration(
                  color: colors.platterRecessed,
                  shape: StadiumBorder(
                    side: BorderSide(color: colors.borderSubtle),
                  ),
                ),
                child: Text(
                  roleLabel,
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: colors.textSecondary),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                displayTitle,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: 18),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 14,
                runSpacing: 12,
                children: <Widget>[
                  _QuickCircleAction(
                    icon: Icons.auto_stories_rounded,
                    label: l10n.nav_stories,
                    onPressed: () => context.go(RoutePaths.stories),
                  ),
                  _QuickCircleAction(
                    icon: Icons.person_outline_rounded,
                    label: l10n.nav_profile,
                    onPressed: () => context.go(RoutePaths.profile),
                  ),
                  _QuickCircleAction(
                    icon: Icons.draw_rounded,
                    label: l10n.nav_studio,
                    onPressed: () => context.go(RoutePaths.studio),
                  ),
                  _QuickCircleAction(
                    icon: Icons.lock_outline_rounded,
                    label: l10n.nav_locked_preview,
                    onPressed: () => context.go(RoutePaths.live),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _FeaturedArtworkPreviewCard(
                badge: l10n.home_featured_card_badge,
                title: l10n.home_featured_card_title,
                meta: l10n.home_featured_card_meta,
                onTap: () => context.go(RoutePaths.stories),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => context.go(RoutePaths.stories),
            child: SpatialPlatter(
              borderRadius: glass.radiusCard,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.home_see_all_stories,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: ShapeDecoration(
                      color: colors.accentPrimary,
                      shape: const CircleBorder(),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 17,
                      color: colors.onAccentPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatMetricItem extends StatelessWidget {
  const _StatMetricItem({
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
        Container(
          width: 36,
          height: 36,
          decoration: ShapeDecoration(
            color: colors.controlFill,
            shape: const CircleBorder(),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 18, color: colors.textPrimary),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: colors.textMuted),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickCircleAction extends StatelessWidget {
  const _QuickCircleAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        GlassIconButton(
          icon: icon,
          tooltip: label,
          filled: true,
          onPressed: onPressed,
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}

/// Demonstrates how vibrant story artwork naturally stands out against
/// calm Pure White Monochrome smoked Liquid Glass chrome.
class _FeaturedArtworkPreviewCard extends StatelessWidget {
  const _FeaturedArtworkPreviewCard({
    required this.badge,
    required this.title,
    required this.meta,
    required this.onTap,
  });

  final String badge;
  final String title;
  final String meta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final glass = context.dvGlass;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: ClipRSuperellipse(
          borderRadius: BorderRadius.circular(glass.radiusCard),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Color(0xFFF6C85F),
                  Color(0xFFE97343),
                  Color(0xFFB73D4C),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: const ShapeDecoration(
                    color: Color(0x47000000),
                    shape: StadiumBorder(),
                  ),
                  child: Text(
                    badge,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  meta,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MonochromeDepthWave extends StatelessWidget {
  const _MonochromeDepthWave();

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;

    return SizedBox(
      height: 76,
      width: double.infinity,
      child: CustomPaint(
        painter: _DepthWavePainter(
          primaryLine: colors.accentPrimary,
          secondaryLine: colors.textMuted,
        ),
      ),
    );
  }
}

final class _DepthWavePainter extends CustomPainter {
  const _DepthWavePainter({
    required this.primaryLine,
    required this.secondaryLine,
  });

  final Color primaryLine;
  final Color secondaryLine;

  @override
  void paint(Canvas canvas, Size size) {
    final primaryPath =
        Path()
          ..moveTo(0, size.height * 0.72)
          ..cubicTo(
            size.width * 0.22,
            size.height * 0.14,
            size.width * 0.44,
            size.height * 0.90,
            size.width * 0.68,
            size.height * 0.36,
          )
          ..quadraticBezierTo(
            size.width * 0.86,
            size.height * 0.12,
            size.width,
            size.height * 0.28,
          );

    final secondaryPath =
        Path()
          ..moveTo(0, size.height * 0.45)
          ..cubicTo(
            size.width * 0.28,
            size.height * 0.84,
            size.width * 0.56,
            size.height * 0.24,
            size.width,
            size.height * 0.58,
          );

    canvas
      ..drawPath(
        secondaryPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = secondaryLine.withValues(alpha: 0.55),
      )
      ..drawPath(
        primaryPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = primaryLine.withValues(alpha: 0.88),
      );

    final focusPoint = Offset(size.width * 0.34, size.height * 0.52);
    canvas
      ..drawCircle(
        focusPoint,
        8,
        Paint()..color = primaryLine.withValues(alpha: 0.18),
      )
      ..drawCircle(focusPoint, 4, Paint()..color = primaryLine);
  }

  @override
  bool shouldRepaint(covariant _DepthWavePainter oldDelegate) {
    return oldDelegate.primaryLine != primaryLine ||
        oldDelegate.secondaryLine != secondaryLine;
  }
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
                            onPressed:
                                () => sessionController.signIn(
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
                            onPressed:
                                () => sessionController.signIn(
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
                            onPressed:
                                () => sessionController.signIn(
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

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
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
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: colors.textSecondary),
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

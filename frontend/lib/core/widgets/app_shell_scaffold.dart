import 'package:docviet_frontend/app/router/route_paths.dart';
import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/app/theme/docviet_glass.dart';
import 'package:docviet_frontend/core/auth/auth_role.dart';
import 'package:docviet_frontend/core/auth/session_controller.dart';
import 'package:docviet_frontend/core/auth/user_session.dart';
import 'package:docviet_frontend/core/widgets/glass_button.dart';
import 'package:docviet_frontend/core/widgets/liquid_glass_surface.dart';
import 'package:docviet_frontend/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Spatial Liquid Glass application shell following Apple visionOS HIG.
///
/// Desktop Web (`>= 840px`):
///   - Ambient warm dark backdrop (`RepaintBoundary`)
///   - Top detached floating pill ornament
///   - Left detached vertical floating pill ornament (borderless icons +
///     Pure White Monochrome active pill)
///   - Centered primary Liquid Glass window (`r = 28px`)
///
/// Mobile Web / PWA (`< 840px`):
///   - Compact top floating pill + primary Liquid Glass window +
///     bottom detached floating pill dock respecting safe area.
class AppShellScaffold extends ConsumerWidget {
  const AppShellScaffold({
    required this.currentPath,
    required this.child,
    super.key,
  });

  final String currentPath;
  final Widget child;

  static const double _desktopBreakpoint = 840;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;
    final glass = context.dvGlass;
    final session = ref.watch(sessionControllerProvider);
    final navItems = _buildNavItems(l10n, session);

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
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= _desktopBreakpoint;

                if (isDesktop) {
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1240),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: <Widget>[
                            _DesktopTopOrnament(
                              currentPath: currentPath,
                              session: session,
                              onAuthAction:
                                  () =>
                                      _handleAuthAction(context, ref, session),
                            ),
                            const SizedBox(height: 18),
                            Expanded(
                              child: Row(
                                children: <Widget>[
                                  _DesktopLeftPillOrnament(
                                    currentPath: currentPath,
                                    items: navItems,
                                    isAuthenticated: session.isAuthenticated,
                                    onAuthAction:
                                        () => _handleAuthAction(
                                          context,
                                          ref,
                                          session,
                                        ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: LiquidGlassSurface(
                                      borderRadius: glass.radiusWindow,
                                      padding: EdgeInsets.zero,
                                      child: child,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    children: <Widget>[
                      _MobileTopOrnament(
                        session: session,
                        onAuthAction:
                            () => _handleAuthAction(context, ref, session),
                      ),
                      if (kDebugMode) ...<Widget>[
                        const SizedBox(height: 8),
                        _DebugRolePillStrip(session: session),
                      ],
                      const SizedBox(height: 10),
                      Expanded(
                        child: LiquidGlassSurface(
                          borderRadius: 24,
                          padding: EdgeInsets.zero,
                          child: child,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _MobileBottomPillOrnament(
                        currentPath: currentPath,
                        items: navItems,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<_NavItem> _buildNavItems(AppLocalizations l10n, UserSession session) {
    return <_NavItem>[
      _NavItem(
        path: RoutePaths.home,
        label: l10n.nav_home,
        icon: Icons.grid_view_rounded,
      ),
      _NavItem(
        path: RoutePaths.stories,
        label: l10n.nav_stories,
        icon: Icons.auto_stories_rounded,
      ),
      if (session.isAuthenticated)
        _NavItem(
          path: RoutePaths.profile,
          label: l10n.nav_profile,
          icon: Icons.person_outline_rounded,
        ),
      if (session.role.canAccessStudio)
        _NavItem(
          path: RoutePaths.studio,
          label: l10n.nav_studio,
          icon: Icons.draw_rounded,
        ),
      if (session.role.canAccessAdmin)
        _NavItem(
          path: RoutePaths.admin,
          label: l10n.nav_admin,
          icon: Icons.shield_outlined,
        ),
    ];
  }

  void _handleAuthAction(
    BuildContext context,
    WidgetRef ref,
    UserSession session,
  ) {
    if (session.isAuthenticated) {
      ref.read(sessionControllerProvider.notifier).signOut();
      return;
    }
    context.go(RoutePaths.login);
  }
}

/// Diffused warm dark environment backdrop providing natural optical light
/// for frosted Liquid Glass surfaces to refract without external image weight.
class AmbientSpatialBackdrop extends StatelessWidget {
  const AmbientSpatialBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                const Color(0xFF141110),
                colors.bgCanvas,
                const Color(0xFF101318),
              ],
            ),
          ),
        ),
        Positioned(
          top: -160,
          left: 0,
          right: 0,
          height: 520,
          child: Center(
            child: SizedBox(
              width: 720,
              height: 520,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: <Color>[
                      colors.ambientWarm,
                      colors.ambientAmber.withValues(alpha: 0.14),
                      Colors.transparent,
                    ],
                    stops: const <double>[0, 0.48, 1],
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -180,
          left: -120,
          width: 620,
          height: 620,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: <Color>[colors.ambientAmber, Colors.transparent],
              ),
            ),
          ),
        ),
        Positioned(
          top: 80,
          right: -140,
          width: 560,
          height: 560,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: <Color>[colors.ambientCool, Colors.transparent],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DesktopTopOrnament extends StatelessWidget {
  const _DesktopTopOrnament({
    required this.currentPath,
    required this.session,
    required this.onAuthAction,
  });

  final String currentPath;
  final UserSession session;
  final VoidCallback onAuthAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 940),
      child: LiquidGlassSurface.pill(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: <Widget>[
            _BrandIdentity(title: l10n.app_title),
            const SizedBox(width: 14),
            Expanded(
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 340),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: ShapeDecoration(
                    color: colors.platterRecessed,
                    shape: StadiumBorder(
                      side: BorderSide(color: colors.borderRecessed),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 13,
                        color: colors.textMuted,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l10n.top_bar_route_hint(currentPath),
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (kDebugMode) ...<Widget>[
              const SizedBox(width: 10),
              _DebugRolePillStrip(session: session, compact: true),
            ],
            const SizedBox(width: 10),
            GlassButton(
              label: session.isAuthenticated ? l10n.nav_logout : l10n.nav_login,
              variant:
                  session.isAuthenticated
                      ? GlassButtonVariant.glass
                      : GlassButtonVariant.primary,
              onPressed: onAuthAction,
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileTopOrnament extends StatelessWidget {
  const _MobileTopOrnament({required this.session, required this.onAuthAction});

  final UserSession session;
  final VoidCallback onAuthAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return LiquidGlassSurface.pill(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: <Widget>[
          _BrandIdentity(title: l10n.app_title),
          const Spacer(),
          _RolePillBadge(role: session.role),
          const SizedBox(width: 8),
          GlassIconButton(
            icon:
                session.isAuthenticated
                    ? Icons.logout_rounded
                    : Icons.login_rounded,
            tooltip: session.isAuthenticated ? l10n.nav_logout : l10n.nav_login,
            isActive: !session.isAuthenticated,
            filled: session.isAuthenticated,
            size: 40,
            onPressed: onAuthAction,
          ),
        ],
      ),
    );
  }
}

class _BrandIdentity extends StatelessWidget {
  const _BrandIdentity({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 28,
          height: 28,
          decoration: ShapeDecoration(
            color: colors.accentPrimary,
            shape: const CircleBorder(),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.auto_stories_rounded,
            size: 16,
            color: colors.onAccentPrimary,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}

class _RolePillBadge extends StatelessWidget {
  const _RolePillBadge({required this.role});

  final AuthRole role;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;

    final label = switch (role) {
      AuthRole.guest => l10n.role_guest,
      AuthRole.reader => l10n.role_reader,
      AuthRole.vipReader => l10n.role_vip_reader,
      AuthRole.creator => l10n.role_creator,
      AuthRole.admin => l10n.role_admin,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: ShapeDecoration(
        color: colors.controlFill,
        shape: StadiumBorder(side: BorderSide(color: colors.borderSubtle)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _DesktopLeftPillOrnament extends StatelessWidget {
  const _DesktopLeftPillOrnament({
    required this.currentPath,
    required this.items,
    required this.isAuthenticated,
    required this.onAuthAction,
  });

  final String currentPath;
  final List<_NavItem> items;
  final bool isAuthenticated;
  final VoidCallback onAuthAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;

    return Center(
      child: LiquidGlassSurface.pill(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final item in items) ...<Widget>[
              GlassIconButton(
                icon: item.icon,
                tooltip: item.label,
                isActive: _isPathActive(currentPath, item.path),
                onPressed: () => context.go(item.path),
              ),
              const SizedBox(height: 6),
            ],
            Container(
              width: 24,
              height: 1,
              margin: const EdgeInsets.symmetric(vertical: 4),
              color: colors.borderSubtle,
            ),
            const SizedBox(height: 4),
            GlassIconButton(
              icon:
                  isAuthenticated ? Icons.logout_rounded : Icons.login_rounded,
              tooltip: isAuthenticated ? l10n.nav_logout : l10n.nav_login,
              onPressed: onAuthAction,
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileBottomPillOrnament extends StatelessWidget {
  const _MobileBottomPillOrnament({
    required this.currentPath,
    required this.items,
  });

  final String currentPath;
  final List<_NavItem> items;

  @override
  Widget build(BuildContext context) {
    return LiquidGlassSurface.pill(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children:
            items.map((item) {
              final isActive = _isPathActive(currentPath, item.path);
              return GlassIconButton(
                icon: item.icon,
                tooltip: item.label,
                isActive: isActive,
                size: 44,
                onPressed: () => context.go(item.path),
              );
            }).toList(),
      ),
    );
  }
}

class _DebugRolePillStrip extends ConsumerWidget {
  const _DebugRolePillStrip({required this.session, this.compact = false});

  final UserSession session;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;
    final controller = ref.read(sessionControllerProvider.notifier);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: ShapeDecoration(
        color: colors.platterRecessed,
        shape: StadiumBorder(side: BorderSide(color: colors.borderRecessed)),
      ),
      child: Wrap(
        spacing: 4,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          if (!compact)
            Padding(
              padding: const EdgeInsets.only(left: 6, right: 4),
              child: Text(
                l10n.debug_role_switcher_label,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: colors.textMuted),
              ),
            ),
          _DebugRoleChip(
            label: l10n.role_guest,
            isSelected: session.role == AuthRole.guest,
            onTap: controller.signOut,
          ),
          _DebugRoleChip(
            label: l10n.role_reader,
            isSelected: session.role == AuthRole.reader,
            onTap:
                () => controller.signIn(
                  userId: 'debug-reader',
                  displayName: l10n.role_reader,
                  role: AuthRole.reader,
                ),
          ),
          _DebugRoleChip(
            label: l10n.role_creator,
            isSelected: session.role == AuthRole.creator,
            onTap:
                () => controller.signIn(
                  userId: 'debug-creator',
                  displayName: l10n.role_creator,
                  role: AuthRole.creator,
                ),
          ),
          _DebugRoleChip(
            label: l10n.role_admin,
            isSelected: session.role == AuthRole.admin,
            onTap:
                () => controller.signIn(
                  userId: 'debug-admin',
                  displayName: l10n.role_admin,
                  role: AuthRole.admin,
                ),
          ),
        ],
      ),
    );
  }
}

class _DebugRoleChip extends StatelessWidget {
  const _DebugRoleChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: ShapeDecoration(
            color: isSelected ? colors.accentPrimary : Colors.transparent,
            shape: const StadiumBorder(),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isSelected ? colors.onAccentPrimary : colors.textSecondary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

bool _isPathActive(String currentPath, String itemPath) {
  if (itemPath == RoutePaths.home) {
    return currentPath == RoutePaths.home;
  }
  return currentPath == itemPath || currentPath.startsWith('$itemPath/');
}

final class _NavItem {
  const _NavItem({required this.path, required this.label, required this.icon});

  final String path;
  final String label;
  final IconData icon;
}

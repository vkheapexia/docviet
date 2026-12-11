import 'package:docviet_frontend/app/router/route_paths.dart';
import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/core/auth/auth_role.dart';
import 'package:docviet_frontend/core/auth/session_controller.dart';
import 'package:docviet_frontend/core/auth/user_session.dart';
import 'package:docviet_frontend/core/widgets/glass_panel.dart';
import 'package:docviet_frontend/core/widgets/neon_button.dart';
import 'package:docviet_frontend/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Responsive Spatial UI shell with Liquid Glass navigation and 0px geometry.
///
/// Uses a side rail on Desktop Web (`>= 840px`) and a floating bottom bar on
/// Mobile Web / PWA (`< 840px`), keeping at most 2-3 `BackdropFilter` layers.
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
    final session = ref.watch(sessionControllerProvider);
    final navItems = _buildNavItems(l10n, session);

    return Scaffold(
      backgroundColor: colors.bgCanvas,
      body: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: IgnorePointer(child: _AmbientCanvasBackdrop()),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth >= _desktopBreakpoint;

                if (isDesktop) {
                  return Column(
                    children: <Widget>[
                      _TopGlassBar(
                        session: session,
                        onAuthAction:
                            () => _handleAuthAction(context, ref, session),
                      ),
                      if (kDebugMode) _DebugSessionStrip(session: session),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            _DesktopGlassRail(
                              currentPath: currentPath,
                              items: navItems,
                            ),
                            Expanded(child: child),
                          ],
                        ),
                      ),
                    ],
                  );
                }

                return Column(
                  children: <Widget>[
                    _TopGlassBar(
                      session: session,
                      onAuthAction:
                          () => _handleAuthAction(context, ref, session),
                    ),
                    if (kDebugMode) _DebugSessionStrip(session: session),
                    Expanded(child: child),
                    _MobileGlassNavBar(
                      currentPath: currentPath,
                      items: navItems,
                    ),
                  ],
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
        icon: Icons.grid_view_sharp,
      ),
      _NavItem(
        path: RoutePaths.stories,
        label: l10n.nav_stories,
        icon: Icons.auto_stories_sharp,
      ),
      if (session.isAuthenticated)
        _NavItem(
          path: RoutePaths.profile,
          label: l10n.nav_profile,
          icon: Icons.person_outline_sharp,
        ),
      if (session.role.canAccessStudio)
        _NavItem(
          path: RoutePaths.studio,
          label: l10n.nav_studio,
          icon: Icons.draw_sharp,
        ),
      if (session.role.canAccessAdmin)
        _NavItem(
          path: RoutePaths.admin,
          label: l10n.nav_admin,
          icon: Icons.admin_panel_settings_outlined,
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

class _AmbientCanvasBackdrop extends StatelessWidget {
  const _AmbientCanvasBackdrop();

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;

    return Stack(
      children: <Widget>[
        Positioned(
          top: -120,
          left: -80,
          width: 420,
          height: 420,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: <Color>[colors.ambientCyan, Colors.transparent],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -140,
          right: -100,
          width: 460,
          height: 460,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: <Color>[colors.ambientViolet, Colors.transparent],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TopGlassBar extends StatelessWidget {
  const _TopGlassBar({required this.session, required this.onAuthAction});

  final UserSession session;
  final VoidCallback onAuthAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: GlassPanel(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: <Widget>[
            Container(width: 10, height: 24, color: colors.neonPrimary),
            const SizedBox(width: 12),
            Text(
              l10n.app_title.toUpperCase(),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
                color: colors.textPrimary,
              ),
            ),
            const Spacer(),
            _RoleBadge(role: session.role),
            const SizedBox(width: 12),
            NeonButton(
              label: session.isAuthenticated ? l10n.nav_logout : l10n.nav_login,
              icon:
                  session.isAuthenticated
                      ? Icons.logout_sharp
                      : Icons.login_sharp,
              variant:
                  session.isAuthenticated
                      ? NeonButtonVariant.ghost
                      : NeonButtonVariant.primary,
              onPressed: onAuthAction,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role});

  final AuthRole role;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;

    final (label, accent) = switch (role) {
      AuthRole.guest => (l10n.role_guest, colors.textSecondary),
      AuthRole.reader => (l10n.role_reader, colors.neonPrimary),
      AuthRole.vipReader => (l10n.role_vip_reader, colors.neonSecondary),
      AuthRole.creator => (l10n.role_creator, colors.neonSecondary),
      AuthRole.admin => (l10n.role_admin, colors.neonDanger),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        border: Border.all(color: accent.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.zero,
      ),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: accent,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _DebugSessionStrip extends ConsumerWidget {
  const _DebugSessionStrip({required this.session});

  final UserSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;
    final controller = ref.read(sessionControllerProvider.notifier);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: colors.bgSurface.withValues(alpha: 0.85),
          border: Border.all(color: colors.borderSubtle),
          borderRadius: BorderRadius.zero,
        ),
        child: Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(
              l10n.debug_role_switcher_label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.textSecondary,
                letterSpacing: 1,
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

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          constraints: const BoxConstraints(minHeight: 28),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? colors.neonPrimary.withValues(alpha: 0.2)
                    : Colors.transparent,
            border: Border.all(
              color: isSelected ? colors.neonPrimary : colors.borderSubtle,
            ),
            borderRadius: BorderRadius.zero,
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isSelected ? colors.neonPrimary : colors.textSecondary,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopGlassRail extends StatelessWidget {
  const _DesktopGlassRail({required this.currentPath, required this.items});

  final String currentPath;
  final List<_NavItem> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
      child: SizedBox(
        width: 210,
        child: GlassPanel(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children:
                items
                    .map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: _RailTile(
                          item: item,
                          isActive: _isPathActive(currentPath, item.path),
                        ),
                      ),
                    )
                    .toList(),
          ),
        ),
      ),
    );
  }
}

class _RailTile extends StatelessWidget {
  const _RailTile({required this.item, required this.isActive});

  final _NavItem item;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => context.go(item.path),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color:
                isActive
                    ? colors.neonPrimary.withValues(alpha: 0.14)
                    : Colors.transparent,
            border: Border.all(
              color: isActive ? colors.neonPrimary : Colors.transparent,
            ),
            borderRadius: BorderRadius.zero,
          ),
          child: Row(
            children: <Widget>[
              Icon(
                item.icon,
                size: 18,
                color: isActive ? colors.neonPrimary : colors.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: isActive ? colors.textPrimary : colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileGlassNavBar extends StatelessWidget {
  const _MobileGlassNavBar({required this.currentPath, required this.items});

  final String currentPath;
  final List<_NavItem> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: GlassPanel(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(
          children:
              items.map((item) {
                final isActive = _isPathActive(currentPath, item.path);
                return Expanded(
                  child: GestureDetector(
                    onTap: () => context.go(item.path),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      decoration: BoxDecoration(
                        color:
                            isActive
                                ? colors.neonPrimary.withValues(alpha: 0.14)
                                : Colors.transparent,
                        border: Border(
                          top: BorderSide(
                            color:
                                isActive
                                    ? colors.neonPrimary
                                    : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        borderRadius: BorderRadius.zero,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            item.icon,
                            size: 18,
                            color:
                                isActive
                                    ? colors.neonPrimary
                                    : colors.textSecondary,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(
                              context,
                            ).textTheme.labelSmall?.copyWith(
                              color:
                                  isActive
                                      ? colors.textPrimary
                                      : colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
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

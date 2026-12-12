import 'package:docviet_frontend/app/router/route_paths.dart';
import 'package:docviet_frontend/app/theme/docviet_colors.dart';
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

/// Layout metrics exposed by [AppShellScaffold] so full-bleed pages can
/// extend artwork behind floating Liquid Glass controls while keeping
/// interactive content clear of the sidebar, top bar, and mobile dock.
@immutable
final class AppShellLayoutData {
  const AppShellLayoutData({
    required this.contentPadding,
    required this.isDesktop,
  });

  static const AppShellLayoutData fallback = AppShellLayoutData(
    contentPadding: EdgeInsets.all(24),
    isDesktop: true,
  );

  final EdgeInsets contentPadding;
  final bool isDesktop;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AppShellLayoutData &&
            other.contentPadding == contentPadding &&
            other.isDesktop == isDesktop);
  }

  @override
  int get hashCode => Object.hash(contentPadding, isDesktop);
}

/// Provides [AppShellLayoutData] to descendant pages inside [AppShellScaffold].
class AppShellInsets extends InheritedWidget {
  const AppShellInsets({required this.data, required super.child, super.key});

  final AppShellLayoutData data;

  static AppShellLayoutData of(BuildContext context) {
    final result = context.dependOnInheritedWidgetOfExactType<AppShellInsets>();
    return result?.data ?? AppShellLayoutData.fallback;
  }

  @override
  bool updateShouldNotify(AppShellInsets oldWidget) => oldWidget.data != data;
}

/// Edge-to-edge Adaptive Liquid Glass shell (Apple HIG macOS / iPadOS / Web).
///
/// - Content spans **100% of the viewport** edge-to-edge underneath floating
///   Liquid Glass controls so hero artwork and scrolling shelves refract
///   naturally behind the translucent chrome.
/// - **Desktop (`>= 900px`):** Floating Liquid Glass Sidebar anchored near the
///   left edge (collapsible `236px ↔ 76px`) + floating glass search & action
///   pills at the top. Zero dead outer voids on 1440px–2560px screens.
/// - **Mobile Web / PWA (`< 900px`):** Floating compact top bar + bottom
///   detached Liquid Glass pill dock respecting safe area.
class AppShellScaffold extends ConsumerStatefulWidget {
  const AppShellScaffold({
    required this.currentPath,
    required this.child,
    super.key,
  });

  final String currentPath;
  final Widget child;

  static const double desktopBreakpoint = 900;
  static const double expandedSidebarWidth = 236;
  static const double collapsedSidebarWidth = 76;
  static const double sidebarOuterInset = 16;

  @override
  ConsumerState<AppShellScaffold> createState() => _AppShellScaffoldState();
}

class _AppShellScaffoldState extends ConsumerState<AppShellScaffold> {
  bool _isSidebarCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;
    final session = ref.watch(sessionControllerProvider);
    final mediaPadding = MediaQuery.paddingOf(context);
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    final primaryNavItems = _buildPrimaryNavItems(l10n, session);
    final workspaceNavItems = _buildWorkspaceNavItems(l10n, session);

    return Scaffold(
      backgroundColor: colors.bgCanvas,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop =
              constraints.maxWidth >= AppShellScaffold.desktopBreakpoint;
          final sidebarWidth =
              _isSidebarCollapsed
                  ? AppShellScaffold.collapsedSidebarWidth
                  : AppShellScaffold.expandedSidebarWidth;

          final contentPadding =
              isDesktop
                  ? EdgeInsets.fromLTRB(
                    AppShellScaffold.sidebarOuterInset + sidebarWidth + 28,
                    mediaPadding.top + 92,
                    32,
                    mediaPadding.bottom + 36,
                  )
                  : EdgeInsets.fromLTRB(
                    16,
                    mediaPadding.top + (kDebugMode ? 116 : 76),
                    16,
                    mediaPadding.bottom + 88,
                  );

          return AppShellInsets(
            data: AppShellLayoutData(
              contentPadding: contentPadding,
              isDesktop: isDesktop,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                // Layer 0: Full-bleed edge-to-edge content extending behind
                // the floating Liquid Glass controls.
                Positioned.fill(child: widget.child),

                // Layer 1: Floating Liquid Glass Navigation & Controls.
                if (isDesktop) ...<Widget>[
                  AnimatedPositioned(
                    duration:
                        disableMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    top: mediaPadding.top + AppShellScaffold.sidebarOuterInset,
                    bottom:
                        mediaPadding.bottom +
                        AppShellScaffold.sidebarOuterInset,
                    left: AppShellScaffold.sidebarOuterInset,
                    width: sidebarWidth,
                    child: _DesktopFloatingSidebar(
                      currentPath: widget.currentPath,
                      session: session,
                      isCollapsed: _isSidebarCollapsed,
                      primaryItems: primaryNavItems,
                      workspaceItems: workspaceNavItems,
                      onToggleCollapse:
                          () => setState(
                            () => _isSidebarCollapsed = !_isSidebarCollapsed,
                          ),
                      onAuthAction: () => _handleAuthAction(session),
                    ),
                  ),
                  AnimatedPositioned(
                    duration:
                        disableMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    top: mediaPadding.top + AppShellScaffold.sidebarOuterInset,
                    left:
                        AppShellScaffold.sidebarOuterInset + sidebarWidth + 28,
                    right: 32,
                    child: _DesktopFloatingTopBar(
                      session: session,
                      onAuthAction: () => _handleAuthAction(session),
                    ),
                  ),
                ] else ...<Widget>[
                  Positioned(
                    top: mediaPadding.top + 10,
                    left: 12,
                    right: 12,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _MobileTopGlassBar(
                          session: session,
                          onAuthAction: () => _handleAuthAction(session),
                        ),
                        if (kDebugMode) ...<Widget>[
                          const SizedBox(height: 8),
                          _DebugRolePillStrip(session: session),
                        ],
                      ],
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: mediaPadding.bottom + 12,
                    child: Center(
                      child: _MobileBottomGlassDock(
                        currentPath: widget.currentPath,
                        items: <_NavItem>[
                          ...primaryNavItems,
                          ...workspaceNavItems,
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  List<_NavItem> _buildPrimaryNavItems(
    AppLocalizations l10n,
    UserSession session,
  ) {
    return <_NavItem>[
      _NavItem(
        path: RoutePaths.home,
        label: l10n.nav_home,
        icon: Icons.home_rounded,
      ),
      _NavItem(
        path: RoutePaths.stories,
        label: l10n.nav_stories,
        icon: Icons.auto_stories_rounded,
      ),
    ];
  }

  List<_NavItem> _buildWorkspaceNavItems(
    AppLocalizations l10n,
    UserSession session,
  ) {
    return <_NavItem>[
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

  void _handleAuthAction(UserSession session) {
    if (session.isAuthenticated) {
      ref.read(sessionControllerProvider.notifier).signOut();
      return;
    }
    context.go(RoutePaths.login);
  }
}

/// Diffused warm dark environment backdrop for auth & focused empty states.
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
                const Color(0xFF151210),
                colors.bgCanvas,
                const Color(0xFF0E1218),
              ],
            ),
          ),
        ),
        Positioned(
          top: -180,
          left: -80,
          width: 760,
          height: 540,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: <Color>[
                  colors.ambientWarm,
                  colors.ambientAmber.withValues(alpha: 0.14),
                  Colors.transparent,
                ],
                stops: const <double>[0, 0.5, 1],
              ),
            ),
          ),
        ),
        Positioned(
          top: 40,
          right: -120,
          width: 620,
          height: 580,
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

class _DesktopFloatingSidebar extends StatelessWidget {
  const _DesktopFloatingSidebar({
    required this.currentPath,
    required this.session,
    required this.isCollapsed,
    required this.primaryItems,
    required this.workspaceItems,
    required this.onToggleCollapse,
    required this.onAuthAction,
  });

  final String currentPath;
  final UserSession session;
  final bool isCollapsed;
  final List<_NavItem> primaryItems;
  final List<_NavItem> workspaceItems;
  final VoidCallback onToggleCollapse;
  final VoidCallback onAuthAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;
    final roleLabel = _localizedRole(l10n, session.role);
    final displayTitle = session.displayName ?? roleLabel;
    final initial = displayTitle.isEmpty ? 'D' : displayTitle[0].toUpperCase();

    return LiquidGlassSurface(
      borderRadius: 24,
      padding: EdgeInsets.symmetric(
        horizontal: isCollapsed ? 10 : 14,
        vertical: 16,
      ),
      child: Column(
        crossAxisAlignment:
            isCollapsed
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.stretch,
        children: <Widget>[
          if (isCollapsed)
            Column(
              children: <Widget>[
                _BrandMark(),
                const SizedBox(height: 10),
                GlassIconButton(
                  icon: Icons.chevron_right_rounded,
                  tooltip: l10n.nav_expand_sidebar,
                  size: 36,
                  onPressed: onToggleCollapse,
                ),
              ],
            )
          else
            Row(
              children: <Widget>[
                _BrandMark(),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.app_title,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                GlassIconButton(
                  icon: Icons.chevron_left_rounded,
                  tooltip: l10n.nav_collapse_sidebar,
                  size: 36,
                  onPressed: onToggleCollapse,
                ),
              ],
            ),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment:
                    isCollapsed
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (!isCollapsed)
                    _SidebarSectionLabel(text: l10n.nav_section_discover),
                  for (final item in primaryItems) ...<Widget>[
                    _SidebarNavTile(
                      item: item,
                      isActive: _isPathActive(currentPath, item.path),
                      isCollapsed: isCollapsed,
                    ),
                    const SizedBox(height: 4),
                  ],
                  if (workspaceItems.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 14),
                    if (!isCollapsed)
                      _SidebarSectionLabel(text: l10n.nav_section_workspace),
                    for (final item in workspaceItems) ...<Widget>[
                      _SidebarNavTile(
                        item: item,
                        isActive: _isPathActive(currentPath, item.path),
                        isCollapsed: isCollapsed,
                      ),
                      const SizedBox(height: 4),
                    ],
                  ],
                  const SizedBox(height: 14),
                  if (!isCollapsed)
                    _SidebarSectionLabel(text: l10n.nav_section_preview),
                  _SidebarNavTile(
                    item: _NavItem(
                      path: RoutePaths.live,
                      label: l10n.nav_locked_preview,
                      icon: Icons.lock_outline_rounded,
                    ),
                    isActive: currentPath == RoutePaths.comingSoon,
                    isCollapsed: isCollapsed,
                  ),
                ],
              ),
            ),
          ),
          Divider(color: colors.borderSubtle),
          const SizedBox(height: 12),
          if (isCollapsed)
            GlassIconButton(
              icon:
                  session.isAuthenticated
                      ? Icons.logout_rounded
                      : Icons.login_rounded,
              tooltip:
                  session.isAuthenticated ? l10n.nav_logout : l10n.nav_login,
              isActive: !session.isAuthenticated,
              size: 44,
              onPressed: onAuthAction,
            )
          else
            Row(
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: ShapeDecoration(
                    color: colors.controlFill,
                    shape: CircleBorder(
                      side: BorderSide(color: colors.borderSubtle),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        displayTitle,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        roleLabel,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                GlassIconButton(
                  icon:
                      session.isAuthenticated
                          ? Icons.logout_rounded
                          : Icons.login_rounded,
                  tooltip:
                      session.isAuthenticated
                          ? l10n.nav_logout
                          : l10n.nav_login,
                  size: 38,
                  onPressed: onAuthAction,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _SidebarSectionLabel extends StatelessWidget {
  const _SidebarSectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colors.textMuted,
          letterSpacing: 0.9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SidebarNavTile extends StatefulWidget {
  const _SidebarNavTile({
    required this.item,
    required this.isActive,
    required this.isCollapsed,
  });

  final _NavItem item;
  final bool isActive;
  final bool isCollapsed;

  @override
  State<_SidebarNavTile> createState() => _SidebarNavTileState();
}

class _SidebarNavTileState extends State<_SidebarNavTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    if (widget.isCollapsed) {
      return GlassIconButton(
        icon: widget.item.icon,
        tooltip: widget.item.label,
        isActive: widget.isActive,
        size: 46,
        onPressed: () => context.go(widget.item.path),
      );
    }

    final background =
        widget.isActive
            ? colors.accentPrimary
            : _isHovered
            ? colors.controlFill
            : Colors.transparent;
    final foreground =
        widget.isActive
            ? colors.onAccentPrimary
            : _isHovered
            ? colors.textPrimary
            : colors.textSecondary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () => context.go(widget.item.path),
        child: AnimatedContainer(
          duration:
              disableMotion ? Duration.zero : const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: ShapeDecoration(
            color: background,
            shape: const StadiumBorder(),
            shadows:
                widget.isActive
                    ? <BoxShadow>[
                      BoxShadow(
                        color: colors.accentPrimary.withValues(alpha: 0.22),
                        blurRadius: 16,
                      ),
                    ]
                    : null,
          ),
          child: Row(
            children: <Widget>[
              Icon(widget.item.icon, size: 19, color: foreground),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.item.label,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight:
                        widget.isActive ? FontWeight.w600 : FontWeight.w500,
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

class _DesktopFloatingTopBar extends StatelessWidget {
  const _DesktopFloatingTopBar({
    required this.session,
    required this.onAuthAction,
  });

  final UserSession session;
  final VoidCallback onAuthAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;

    return Row(
      children: <Widget>[
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => context.go(RoutePaths.stories),
                child: LiquidGlassSurface.pill(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.top_bar_search_placeholder,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const Spacer(),
        LiquidGlassSurface.pill(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (kDebugMode) ...<Widget>[
                _DebugRolePillStrip(session: session, compact: true),
                const SizedBox(width: 8),
              ],
              GlassButton(
                label:
                    session.isAuthenticated ? l10n.nav_logout : l10n.nav_login,
                variant:
                    session.isAuthenticated
                        ? GlassButtonVariant.glass
                        : GlassButtonVariant.primary,
                onPressed: onAuthAction,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MobileTopGlassBar extends StatelessWidget {
  const _MobileTopGlassBar({required this.session, required this.onAuthAction});

  final UserSession session;
  final VoidCallback onAuthAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;

    return LiquidGlassSurface.pill(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: <Widget>[
          _BrandMark(),
          const SizedBox(width: 10),
          Text(
            l10n.app_title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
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

class _MobileBottomGlassDock extends StatelessWidget {
  const _MobileBottomGlassDock({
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
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (var i = 0; i < items.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 6),
            GlassIconButton(
              icon: items[i].icon,
              tooltip: items[i].label,
              isActive: _isPathActive(currentPath, items[i].path),
              size: 44,
              onPressed: () => context.go(items[i].path),
            ),
          ],
        ],
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;

    return Container(
      width: 30,
      height: 30,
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: ShapeDecoration(
        color: colors.controlFill,
        shape: StadiumBorder(side: BorderSide(color: colors.borderSubtle)),
      ),
      child: Text(
        _localizedRole(l10n, role),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      decoration: ShapeDecoration(
        color: colors.platterRecessed,
        shape: StadiumBorder(side: BorderSide(color: colors.borderRecessed)),
      ),
      child: Wrap(
        spacing: 2,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          if (!compact)
            Padding(
              padding: const EdgeInsets.only(left: 8, right: 4),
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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

String _localizedRole(AppLocalizations l10n, AuthRole role) {
  return switch (role) {
    AuthRole.guest => l10n.role_guest,
    AuthRole.reader => l10n.role_reader,
    AuthRole.vipReader => l10n.role_vip_reader,
    AuthRole.creator => l10n.role_creator,
    AuthRole.admin => l10n.role_admin,
  };
}

final class _NavItem {
  const _NavItem({required this.path, required this.label, required this.icon});

  final String path;
  final String label;
  final IconData icon;
}

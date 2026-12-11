import 'package:docviet_frontend/app/router/route_guards.dart';
import 'package:docviet_frontend/app/router/route_paths.dart';
import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/core/auth/auth_role.dart';
import 'package:docviet_frontend/core/auth/session_controller.dart';
import 'package:docviet_frontend/core/config/app_config_providers.dart';
import 'package:docviet_frontend/core/widgets/glass_panel.dart';
import 'package:docviet_frontend/core/widgets/neon_button.dart';
import 'package:docviet_frontend/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Home skeleton page showcasing DocViet's Dark Liquid Glass design system,
/// public env/feature-flag diagnostics, and quick route guard navigation.
class HomeSkeletonPage extends ConsumerWidget {
  const HomeSkeletonPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;
    final env = ref.watch(appEnvProvider);
    final session = ref.watch(sessionControllerProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              GlassPanel(
                isActive: true,
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.home_page_title,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(color: colors.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.home_page_subtitle,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: <Widget>[
                        NeonButton(
                          label: l10n.home_open_stories_cta,
                          icon: Icons.auto_stories_sharp,
                          onPressed: () => context.go(RoutePaths.stories),
                        ),
                        NeonButton(
                          label: l10n.home_open_studio_cta,
                          icon: Icons.draw_sharp,
                          variant: NeonButtonVariant.secondary,
                          onPressed: () => context.go(RoutePaths.studio),
                        ),
                        NeonButton(
                          label: l10n.home_open_coming_soon_cta,
                          icon: Icons.lock_outline_sharp,
                          variant: NeonButtonVariant.ghost,
                          onPressed: () => context.go(RoutePaths.live),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.home_routes_section_title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: <Widget>[
                  _DiagnosticTile(
                    label: l10n.common_role_label,
                    value: _localizedRole(l10n, session.role),
                    accent: colors.neonPrimary,
                  ),
                  _DiagnosticTile(
                    label: l10n.common_api_base_url_label,
                    value: env.apiBaseUri.toString(),
                    accent: colors.neonSecondary,
                  ),
                  _DiagnosticTile(
                    label: l10n.common_feature_flags_label,
                    value:
                        env.features.vipReader ||
                                env.features.creatorPackage ||
                                env.features.live ||
                                env.features.store
                            ? l10n.common_enabled
                            : l10n.common_disabled,
                    accent: colors.neonSuccess,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiagnosticTile extends StatelessWidget {
  const _DiagnosticTile({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.dvColors;

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 260, maxWidth: 310),
      child: GlassPanel(
        enableBlur: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.textSecondary,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StoriesSkeletonPage extends StatelessWidget {
  const StoriesSkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SectionSkeletonView(
      title: l10n.stories_page_title,
      subtitle: l10n.stories_page_subtitle,
      accent: context.dvColors.neonPrimary,
    );
  }
}

class ProfileSkeletonPage extends StatelessWidget {
  const ProfileSkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SectionSkeletonView(
      title: l10n.profile_page_title,
      subtitle: l10n.profile_page_subtitle,
      accent: context.dvColors.neonPrimary,
    );
  }
}

class StudioSkeletonPage extends StatelessWidget {
  const StudioSkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SectionSkeletonView(
      title: l10n.studio_page_title,
      subtitle: l10n.studio_page_subtitle,
      accent: context.dvColors.neonSecondary,
    );
  }
}

class AdminSkeletonPage extends StatelessWidget {
  const AdminSkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SectionSkeletonView(
      title: l10n.admin_page_title,
      subtitle: l10n.admin_page_subtitle,
      accent: context.dvColors.neonDanger,
    );
  }
}

class ComingSoonSkeletonPage extends StatelessWidget {
  const ComingSoonSkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SectionSkeletonView(
      title: l10n.coming_soon_page_title,
      subtitle: l10n.coming_soon_page_subtitle,
      accent: context.dvColors.neonSecondary,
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
      title: l10n.not_found_page_title,
      subtitle: l10n.not_found_page_subtitle,
      accent: context.dvColors.neonDanger,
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
    final safeFrom = RouteGuards.sanitizeInternalRedirect(fromPath);
    final sessionController = ref.read(sessionControllerProvider.notifier);

    return Scaffold(
      backgroundColor: colors.bgCanvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: GlassPanel(
                isActive: true,
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      l10n.auth_login_title,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(color: colors.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.auth_login_subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    if (safeFrom != null) ...<Widget>[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.neonPrimary.withValues(alpha: 0.1),
                          border: Border.all(
                            color: colors.neonPrimary.withValues(alpha: 0.5),
                          ),
                          borderRadius: BorderRadius.zero,
                        ),
                        child: Text(
                          l10n.auth_login_redirect_notice(safeFrom),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.neonPrimary),
                        ),
                      ),
                    ],
                    if (kDebugMode) ...<Widget>[
                      const SizedBox(height: 20),
                      NeonButton(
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
                      NeonButton(
                        label: l10n.auth_debug_sign_in_creator,
                        variant: NeonButtonVariant.secondary,
                        expand: true,
                        onPressed:
                            () => sessionController.signIn(
                              userId: 'debug-creator',
                              displayName: l10n.role_creator,
                              role: AuthRole.creator,
                            ),
                      ),
                      const SizedBox(height: 10),
                      NeonButton(
                        label: l10n.auth_debug_sign_in_admin,
                        variant: NeonButtonVariant.danger,
                        expand: true,
                        onPressed:
                            () => sessionController.signIn(
                              userId: 'debug-admin',
                              displayName: l10n.role_admin,
                              role: AuthRole.admin,
                            ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    NeonButton(
                      label: l10n.common_back_home,
                      variant: NeonButtonVariant.ghost,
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
    );
  }
}

class _SectionSkeletonView extends StatelessWidget {
  const _SectionSkeletonView({
    required this.title,
    required this.subtitle,
    required this.accent,
    this.showHomeButton = false,
  });

  final String title;
  final String subtitle;
  final Color accent;
  final bool showHomeButton;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: GlassPanel(
            isActive: true,
            neonColor: accent,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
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
                  const SizedBox(height: 20),
                  NeonButton(
                    label: l10n.common_back_home,
                    icon: Icons.arrow_back_sharp,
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

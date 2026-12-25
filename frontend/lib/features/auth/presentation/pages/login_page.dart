import 'package:docviet_frontend/app/router/route_guards.dart';
import 'package:docviet_frontend/app/router/route_paths.dart';
import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/app/theme/docviet_glass.dart';
import 'package:docviet_frontend/core/auth/auth_role.dart';
import 'package:docviet_frontend/core/auth/session_controller.dart';
import 'package:docviet_frontend/core/error/failure.dart';
import 'package:docviet_frontend/core/error/failure_l10n.dart';
import 'package:docviet_frontend/core/widgets/app_shell_scaffold.dart';
import 'package:docviet_frontend/core/widgets/glass_button.dart';
import 'package:docviet_frontend/core/widgets/liquid_glass_surface.dart';
import 'package:docviet_frontend/core/widgets/locale_switcher.dart';
import 'package:docviet_frontend/core/widgets/spatial_platter.dart';
import 'package:docviet_frontend/features/auth/presentation/controllers/auth_controller.dart';
import 'package:docviet_frontend/features/auth/presentation/widgets/google_sign_in_button.dart';
import 'package:docviet_frontend/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// DocViet Sign-In page styled with Apple Liquid Glass & Pure White Monochrome.
class LoginPage extends ConsumerWidget {
  const LoginPage({super.key, this.fromPath, this.errorCode});

  final String? fromPath;
  final String? errorCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;
    final glass = context.dvGlass;
    final authState = ref.watch(authControllerProvider);
    final authController = ref.read(authControllerProvider.notifier);
    final sessionController = ref.read(sessionControllerProvider.notifier);

    final safeFrom = RouteGuards.sanitizeInternalRedirect(fromPath);
    final activeFailure =
        authState.failure ??
        (errorCode != null && errorCode!.trim().isNotEmpty
            ? AuthController.failureFromRedirectCode(errorCode!)
            : null);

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
            child: Stack(
              children: <Widget>[
                const Positioned(
                  top: 16,
                  right: 20,
                  child: LiquidGlassSurface.pill(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: LocaleSwitcher(),
                  ),
                ),
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 72, 24, 24),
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
                            if (activeFailure != null) ...<Widget>[
                              const SizedBox(height: 16),
                              _AuthErrorBanner(failure: activeFailure),
                            ],
                            const SizedBox(height: 22),
                            GoogleSignInButton(
                              isLoading: authState.isLoading,
                              onPressed: () => authController.signInWithGoogle(
                                fromPath: safeFrom,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              l10n.auth_security_note,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: colors.textMuted),
                            ),
                            if (kDebugMode) ...<Widget>[
                              const SizedBox(height: 20),
                              Divider(color: colors.borderSubtle),
                              const SizedBox(height: 12),
                              Text(
                                l10n.auth_debug_tools_label,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: colors.textMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              const SizedBox(height: 10),
                              GlassButton(
                                label: l10n.auth_debug_sign_in_reader,
                                variant: GlassButtonVariant.glass,
                                expand: true,
                                onPressed: () => sessionController.signIn(
                                  userId: 'debug-reader',
                                  displayName: l10n.role_reader,
                                  role: AuthRole.reader,
                                ),
                              ),
                              const SizedBox(height: 8),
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
                              const SizedBox(height: 8),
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthErrorBanner extends StatelessWidget {
  const _AuthErrorBanner({required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;
    final glass = context.dvGlass;
    final traceLabel = failure.toLocalizedTraceLabel(l10n);

    return SpatialPlatter(
      key: const Key('auth_error_banner'),
      tone: SpatialPlatterTone.recessed,
      borderRadius: glass.radiusControl,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: colors.semanticDanger,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  failure.toLocalizedMessage(l10n),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: colors.textPrimary),
                ),
                if (traceLabel != null) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    traceLabel,
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(color: colors.textMuted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

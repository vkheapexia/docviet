import 'dart:async';

import 'package:docviet_frontend/app/router/route_paths.dart';
import 'package:docviet_frontend/app/theme/docviet_colors.dart';
import 'package:docviet_frontend/app/theme/docviet_glass.dart';
import 'package:docviet_frontend/core/error/failure.dart';
import 'package:docviet_frontend/core/error/failure_l10n.dart';
import 'package:docviet_frontend/core/widgets/app_shell_scaffold.dart';
import 'package:docviet_frontend/core/widgets/glass_button.dart';
import 'package:docviet_frontend/core/widgets/liquid_glass_surface.dart';
import 'package:docviet_frontend/core/widgets/spatial_platter.dart';
import 'package:docviet_frontend/features/auth/presentation/controllers/auth_controller.dart';
import 'package:docviet_frontend/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Landing route (`/auth/callback`) invoked after `DocViet.Api` finishes the
/// Google OAuth exchange and sets the `HttpOnly` refresh cookie.
///
/// Exchanges the cookie for an in-memory JWT via `POST /api/v1/auth/refresh`
/// (zero tokens in URL) and redirects safely to `returnTo` or Home.
class AuthCallbackPage extends ConsumerStatefulWidget {
  const AuthCallbackPage({super.key, this.returnTo});

  final String? returnTo;

  @override
  ConsumerState<AuthCallbackPage> createState() => _AuthCallbackPageState();
}

class _AuthCallbackPageState extends ConsumerState<AuthCallbackPage> {
  Failure? _failure;
  bool _isVerifying = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_completeSignIn());
      }
    });
  }

  Future<void> _completeSignIn() async {
    final result = await ref
        .read(authControllerProvider.notifier)
        .completeOAuthCallback();

    if (!mounted) {
      return;
    }

    result.fold(
      onSuccess: (_) {
        // SessionController notification triggers RouteGuards to navigate
        // cleanly to safe `returnTo` (or Home) in a single router transition.
      },
      onFailure: (failure) {
        setState(() {
          _isVerifying = false;
          _failure = failure;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.dvColors;
    final glass = context.dvGlass;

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
                        Text(
                          _isVerifying
                              ? l10n.auth_callback_title
                              : l10n.auth_callback_failed_title,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(color: colors.textPrimary),
                        ),
                        const SizedBox(height: 12),
                        if (_isVerifying) ...<Widget>[
                          SpatialPlatter(
                            tone: SpatialPlatterTone.recessed,
                            borderRadius: glass.radiusControl,
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: <Widget>[
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: colors.accentPrimary,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    l10n.auth_callback_verifying,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: colors.textSecondary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else if (_failure != null) ...<Widget>[
                          SpatialPlatter(
                            tone: SpatialPlatterTone.recessed,
                            borderRadius: glass.radiusControl,
                            padding: const EdgeInsets.all(14),
                            child: Text(
                              _failure!.toLocalizedMessage(l10n),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.textPrimary),
                            ),
                          ),
                          const SizedBox(height: 20),
                          GlassButton(
                            label: l10n.auth_retry_sign_in,
                            expand: true,
                            onPressed: () => context.go(RoutePaths.login),
                          ),
                          const SizedBox(height: 10),
                          GlassButton(
                            label: l10n.common_back_home,
                            variant: GlassButtonVariant.ghost,
                            expand: true,
                            onPressed: () => context.go(RoutePaths.home),
                          ),
                        ],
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

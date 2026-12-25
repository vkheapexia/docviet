import 'package:docviet_frontend/core/widgets/glass_button.dart';
import 'package:docviet_frontend/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Pure White Monochrome primary CTA triggering the Google OAuth PKCE flow.
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({
    required this.isLoading,
    required this.onPressed,
    super.key,
  });

  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return GlassButton(
      key: const Key('google_sign_in_button'),
      label: isLoading ? l10n.auth_signing_in : l10n.auth_continue_with_google,
      icon: isLoading ? Icons.hourglass_top_rounded : Icons.login_rounded,
      expand: true,
      onPressed: isLoading ? null : onPressed,
    );
  }
}

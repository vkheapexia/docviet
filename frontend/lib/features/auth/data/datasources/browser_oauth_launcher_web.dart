import 'package:web/web.dart' as web;

/// Navigates the browser window to start a top-level OAuth authorization flow.
abstract interface class OAuthRedirectLauncher {
  Future<void> launch(Uri authorizationUri);

  /// Current browser path (used by `bootstrap` to skip duplicate hydration on
  /// `/auth/callback`).
  String currentLocationPath();
}

final class PlatformOAuthRedirectLauncher implements OAuthRedirectLauncher {
  const PlatformOAuthRedirectLauncher();

  @override
  Future<void> launch(Uri authorizationUri) async {
    web.window.location.assign(authorizationUri.toString());
  }

  @override
  String currentLocationPath() => web.window.location.pathname;
}

/// Navigates the browser window to start a top-level OAuth authorization flow.
abstract interface class OAuthRedirectLauncher {
  Future<void> launch(Uri authorizationUri);

  /// Current browser path (empty outside Web).
  String currentLocationPath();
}

final class PlatformOAuthRedirectLauncher implements OAuthRedirectLauncher {
  const PlatformOAuthRedirectLauncher();

  @override
  Future<void> launch(Uri authorizationUri) async {
    throw UnsupportedError(
      'Top-level browser OAuth redirect is only supported on Web in Phase 0-1.',
    );
  }

  @override
  String currentLocationPath() => '';
}

import 'dart:async';

import 'package:docviet_frontend/app/app.dart';
import 'package:docviet_frontend/app/router/route_paths.dart';
import 'package:docviet_frontend/core/network/network_providers.dart';
import 'package:docviet_frontend/features/auth/presentation/controllers/auth_controller.dart';
import 'package:docviet_frontend/features/auth/presentation/controllers/auth_providers.dart';
import 'package:docviet_frontend/features/auth/presentation/controllers/auth_token_delegate_impl.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

/// Shared application bootstrapper (error hooks, URL strategy, Riverpod scope,
/// and initial `HttpOnly` cookie session hydration).
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    usePathUrlStrategy();
  }

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
    }
    return true;
  };

  final container = ProviderContainer(
    overrides: [
      authTokenDelegateProvider.overrideWith(buildDocVietAuthTokenDelegate),
    ],
  );

  // Hydrate existing HttpOnly refresh cookie before mounting GoRouter so F5
  // reloads on protected routes (e.g. /profile) stay signed in without flicker.
  // Skip when landing on /auth/callback because AuthCallbackPage owns that exchange.
  final currentPath = container
      .read(oauthRedirectLauncherProvider)
      .currentLocationPath();
  if (currentPath != RoutePaths.authCallback) {
    try {
      await container
          .read(authControllerProvider.notifier)
          .hydrateSession()
          .timeout(const Duration(seconds: 4));
    } on Object {
      // Fall back quietly to Guest mode when backend is unreachable on startup.
    }
  }

  runApp(
    UncontrolledProviderScope(container: container, child: const DocVietApp()),
  );
}

import 'package:docviet_frontend/app/router/app_router.dart';
import 'package:docviet_frontend/app/theme/app_theme.dart';
import 'package:docviet_frontend/core/config/locale_controller.dart';
import 'package:docviet_frontend/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Root DocViet Flutter application widget.
class DocVietApp extends ConsumerWidget {
  const DocVietApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(localeControllerProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: AppTheme.dark(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      onGenerateTitle: (context) => AppLocalizations.of(context).app_title,
    );
  }
}

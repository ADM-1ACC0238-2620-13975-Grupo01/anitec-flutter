// Feature context: root widget composition and localization.

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/designsystem/theme.dart';
import '../core/i18n/locale_controller.dart';
import '../core/sync/background_sync_providers.dart';
import '../l10n/app_localizations.dart';
import '../reminders/reminders_providers.dart';
import '../subscriptions/subscriptions_providers.dart';
import 'router.dart';

/// Root widget: applies the AniTec theme, the chosen language and the session-aware router.
class AniTecApp extends ConsumerWidget {
  const AniTecApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    // Start-up hooks: activity reminders and the return from the Stripe checkout (deep link).
    ref.watch(reminderBootstrapProvider);
    ref.watch(backgroundSyncProvider);
    ref.watch(checkoutReturnNavigationProvider(router));
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: buildAniTecTheme(),
      locale: ref.watch(languageControllerProvider).locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}

// Preferences are resolved before runApp so locale-dependent providers never observe an uninitialized store.

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/anitec_app.dart';
import 'core/i18n/locale_controller.dart';
import 'core/sync/background_sync.dart';
import 'core/sync/background_sync_providers.dart';

/// Loads the shared preferences before the first frame and starts [AniTecApp] inside Riverpod.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();

  // Background sync of the offline queue runs through Android's WorkManager.
  final backgroundSync = !kIsWeb && Platform.isAndroid;
  if (backgroundSync) await WorkmanagerSyncScheduler.initialize();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        if (backgroundSync)
          backgroundSyncSchedulerProvider.overrideWithValue(
            WorkmanagerSyncScheduler(),
          ),
      ],
      child: const AniTecApp(),
    ),
  );
}

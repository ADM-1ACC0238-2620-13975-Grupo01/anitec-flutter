// Feature context: livestock dependency providers.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/network/network_providers.dart';
import '../core/session/session_providers.dart';
import '../core/sync/sync_providers.dart';
import 'data/livestock_repository_impl.dart';
import 'domain/livestock.dart';
import 'domain/livestock_repository.dart';

/// Livestock repository: reads the local cache and refreshes it from the API.
final livestockRepositoryProvider = Provider<LivestockRepository>(
  (ref) => LivestockRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(appDatabaseProvider),
    ref.watch(sessionReaderProvider),
    ref.watch(outboxQueueProvider),
  ),
);

/// The cached farms, live.
final herdsProvider = StreamProvider.autoDispose<List<Herd>>(
  (ref) => ref.watch(livestockRepositoryProvider).watchHerds(),
);

/// The cached corrals, live.
final corralsProvider = StreamProvider.autoDispose<List<Corral>>(
  (ref) => ref.watch(livestockRepositoryProvider).watchCorrals(),
);

/// The cached animals, archived and offline ones included, live.
final animalsProvider = StreamProvider.autoDispose<List<Animal>>(
  (ref) => ref.watch(livestockRepositoryProvider).watchAnimals(),
);

// Feature context: financial dependency providers.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/network/network_providers.dart';
import '../core/session/session_providers.dart';
import '../core/sync/sync_providers.dart';
import 'data/financial_repository_impl.dart';
import 'domain/financial_record.dart';
import 'domain/financial_repository.dart';

/// Financial repository: reads the local cache, refreshes it from the API and writes records.
final financialRepositoryProvider = Provider<FinancialRepository>(
  (ref) => FinancialRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(appDatabaseProvider),
    ref.watch(sessionReaderProvider),
    ref.watch(outboxQueueProvider),
  ),
);

/// The cached records of the signed-in rancher, newest first.
final financialRecordsProvider =
    StreamProvider.autoDispose<List<FinancialRecord>>(
      (ref) => ref.watch(financialRepositoryProvider).watchRecords(),
    );

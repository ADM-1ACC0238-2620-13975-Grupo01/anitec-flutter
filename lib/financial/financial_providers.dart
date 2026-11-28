// Feature context: financial dependency providers.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import '../core/network/network_providers.dart';
import '../core/session/session_providers.dart';
import 'data/financial_repository_impl.dart';
import 'domain/financial_repository.dart';

/// Financial repository: reads the local cache and refreshes it from the API.
final financialRepositoryProvider = Provider<FinancialRepository>(
  (ref) => FinancialRepositoryImpl(
    ref.watch(dioProvider),
    ref.watch(appDatabaseProvider),
    ref.watch(sessionReaderProvider),
  ),
);

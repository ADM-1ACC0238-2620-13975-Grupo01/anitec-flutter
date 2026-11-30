// Cache refresh coordinator: consent and livestock data must arrive before their dependent modules.

import '../../activities/domain/activities_repository.dart';
import '../../devices/domain/devices_repository.dart';
import '../../financial/domain/financial_repository.dart';
import '../../livestock/domain/livestock_repository.dart';
import '../../sanitary/domain/sanitary_repository.dart';
import '../../veterinary/domain/veterinary_repository.dart';
import '../network/app_error.dart';
import '../session/session_reader.dart';

/// Refreshes the local cache from the API.
///
/// The order matters, as in the Android app: what a veterinarian sees depends on who accepted them, so
/// the clients come first; records and devices depend on the animals and farms already cached. The
/// requests go one after the other because the hosted database allows few connections. A run that is
/// already going is joined, not started twice.
class DataRefresher {
  DataRefresher({
    required this.session,
    required this.veterinary,
    required this.livestock,
    required this.sanitary,
    required this.activities,
    required this.financial,
    required this.devices,
  });

  final SessionReader session;
  final VeterinaryRepository veterinary;
  final LivestockRepository livestock;
  final SanitaryRepository sanitary;
  final ActivitiesRepository activities;
  final FinancialRepository financial;
  final DevicesRepository devices;

  Future<void>? _running;

  /// Refreshes everything the signed-in user can see. The first failure stops the run and surfaces as an
  /// `AppException`; what was already refreshed stays cached.
  Future<void> refreshAll() =>
      _running ??= _run().whenComplete(() => _running = null);

  Future<void> _run() async {
    if (session() == null) return;
    try {
      await veterinary.refresh();
      await livestock.refresh();
      await sanitary.refresh();
      await activities.refresh();
      await financial.refresh();
      await devices.refresh();
    } on AppException {
      rethrow;
    } catch (error) {
      // A failure of the local database, not of the network. Report it like any other failed refresh,
      // so the screens show an error they can retry instead of waiting forever.
      throw AppException(UnknownError(error.toString()));
    }
  }
}

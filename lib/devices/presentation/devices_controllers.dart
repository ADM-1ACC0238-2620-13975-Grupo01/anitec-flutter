// Feature context: state of the devices list, form and reading history.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_error.dart';
import '../../core/session/session_controller.dart';
import '../../core/session/user_session.dart';
import '../../livestock/livestock_providers.dart';
import '../devices_providers.dart';
import '../domain/device.dart';

/// A device with the name of the farm or animal it is attached to.
class DeviceItem {
  const DeviceItem(this.device, {this.herdName, this.animalName});

  final Device device;
  final String? herdName;
  final String? animalName;
}

/// The cached devices with where each one is. Null until the first read of the cache.
final deviceItemsProvider = Provider.autoDispose<List<DeviceItem>?>((ref) {
  final devices = ref.watch(devicesProvider).value;
  if (devices == null) return null;
  final herds = {
    for (final herd in ref.watch(deviceHerdsProvider).value ?? const [])
      herd.id: herd.name,
  };
  final animals = {
    for (final animal in ref.watch(deviceAnimalsProvider).value ?? const [])
      animal.id: animal.name,
  };
  return [
    for (final device in devices)
      DeviceItem(
        device,
        herdName: herds[device.herdId],
        animalName: animals[device.animalId],
      ),
  ];
});

/// Only ranchers manage devices; a veterinarian reads them.
final canManageDevicesProvider = Provider.autoDispose<bool>((ref) {
  final session = ref.watch(sessionControllerProvider);
  return session is SignedIn && session.session.role == UserRole.rancher;
});

class DevicesListState {
  const DevicesListState({this.refreshing = false, this.error});

  final bool refreshing;

  /// Why the last refresh or delete failed; cleared when the screen has shown it.
  final AppError? error;
}

final devicesListControllerProvider =
    NotifierProvider.autoDispose<DevicesListController, DevicesListState>(
      DevicesListController.new,
    );

/// Refreshes the cache on open and on pull, and deletes devices (online only).
class DevicesListController extends Notifier<DevicesListState> {
  @override
  DevicesListState build() {
    Future.microtask(refresh);
    return const DevicesListState();
  }

  Future<void> refresh() async {
    state = const DevicesListState(refreshing: true);
    try {
      // Devices are scoped by the farms and animals the user can see, so livestock goes first.
      await ref.read(livestockRepositoryProvider).refresh();
      await ref.read(devicesRepositoryProvider).refresh();
      if (ref.mounted) state = const DevicesListState();
    } on AppException catch (e) {
      if (ref.mounted) state = DevicesListState(error: e.error);
    }
  }

  Future<void> delete(Device device) async {
    try {
      await ref.read(devicesRepositoryProvider).delete(device.id);
    } on AppException catch (e) {
      if (ref.mounted) state = DevicesListState(error: e.error);
    }
  }

  void errorShown() => state = const DevicesListState();
}

/// Where a device is attached.
enum DeviceTarget { herd, animal }

/// State of the create and edit form.
class DeviceFormState {
  const DeviceFormState({
    this.name = '',
    this.type = DeviceTypes.smartCollar,
    this.serialNumber = '',
    this.status = DeviceStatuses.online,
    this.target = DeviceTarget.herd,
    this.herdId,
    this.animalId,
    this.showErrors = false,
    this.saving = false,
    this.done = false,
    this.error,
  });

  final String name;
  final String type;
  final String serialNumber;
  final String status;
  final DeviceTarget target;
  final int? herdId;
  final int? animalId;
  final bool showErrors;
  final bool saving;

  /// The device was saved, or it is gone from the cache: the form closes.
  final bool done;
  final AppError? error;

  bool get nameMissing => name.trim().isEmpty;
  bool get serialMissing => serialNumber.trim().isEmpty;
  bool get targetMissing =>
      (target == DeviceTarget.herd ? herdId : animalId) == null;
  bool get isValid => !nameMissing && !serialMissing && !targetMissing;

  DeviceFormState copyWith({
    String? name,
    String? type,
    String? serialNumber,
    String? status,
    DeviceTarget? target,
    int? herdId,
    int? animalId,
    bool? showErrors,
    bool? saving,
    bool? done,
    AppError? error,
    bool clearError = false,
  }) => DeviceFormState(
    name: name ?? this.name,
    type: type ?? this.type,
    serialNumber: serialNumber ?? this.serialNumber,
    status: status ?? this.status,
    target: target ?? this.target,
    herdId: herdId ?? this.herdId,
    animalId: animalId ?? this.animalId,
    showErrors: showErrors ?? this.showErrors,
    saving: saving ?? this.saving,
    done: done ?? this.done,
    error: clearError ? null : error ?? this.error,
  );
}

/// A form for a new device (`null`) or for the device with that id.
final deviceFormControllerProvider = NotifierProvider.autoDispose
    .family<DeviceFormController, DeviceFormState, int?>(
      DeviceFormController.new,
    );

class DeviceFormController extends Notifier<DeviceFormState> {
  DeviceFormController(this.deviceId);

  /// Device being edited, or null for a new one.
  final int? deviceId;

  @override
  DeviceFormState build() {
    Future.microtask(_load);
    return const DeviceFormState();
  }

  Future<void> _load() async {
    if (deviceId == null) {
      // A new device starts on the first farm.
      final herds = await ref
          .read(livestockRepositoryProvider)
          .watchHerds()
          .first;
      if (ref.mounted && herds.isNotEmpty && state.herdId == null) {
        state = state.copyWith(herdId: herds.first.id);
      }
      return;
    }
    final devices = await ref
        .read(devicesRepositoryProvider)
        .watchDevices()
        .first;
    if (!ref.mounted) return;
    final device = devices.where((d) => d.id == deviceId).firstOrNull;
    if (device == null) {
      state = state.copyWith(done: true);
      return;
    }
    state = DeviceFormState(
      name: device.name,
      type: DeviceTypes.normalize(device.type),
      serialNumber: device.serialNumber,
      status: DeviceStatuses.normalize(device.status),
      target: device.animalId != null ? DeviceTarget.animal : DeviceTarget.herd,
      herdId: device.herdId,
      animalId: device.animalId,
    );
  }

  void setName(String value) => state = state.copyWith(name: value);

  void setType(String value) => state = state.copyWith(type: value);

  void setSerialNumber(String value) =>
      state = state.copyWith(serialNumber: value);

  void setStatus(String value) => state = state.copyWith(status: value);

  void setTarget(DeviceTarget value) => state = state.copyWith(target: value);

  void setHerd(int value) => state = state.copyWith(herdId: value);

  void setAnimal(int value) => state = state.copyWith(animalId: value);

  void errorShown() => state = state.copyWith(clearError: true);

  Future<void> save() async {
    final current = state;
    if (current.saving) return;
    if (!current.isValid) {
      state = current.copyWith(showErrors: true);
      return;
    }
    state = current.copyWith(saving: true, clearError: true);
    // A device belongs to a farm or to an animal, never both.
    final draft = DeviceDraft(
      name: current.name,
      type: current.type,
      serialNumber: current.serialNumber,
      status: current.status,
      herdId: current.target == DeviceTarget.herd ? current.herdId : null,
      animalId: current.target == DeviceTarget.animal ? current.animalId : null,
    );
    final repository = ref.read(devicesRepositoryProvider);
    try {
      if (deviceId == null) {
        await repository.create(draft);
      } else {
        await repository.update(deviceId!, draft);
      }
      if (ref.mounted) state = state.copyWith(saving: false, done: true);
    } on AppException catch (e) {
      if (ref.mounted) state = state.copyWith(saving: false, error: e.error);
    }
  }
}

/// State of the reading history screen.
class DeviceHistoryState {
  const DeviceHistoryState({
    this.latest,
    this.readings = const [],
    this.loading = true,
    this.error,
  });

  final DeviceReading? latest;

  /// Newest first.
  final List<DeviceReading> readings;

  /// True until the first answer (or failure) of the server.
  final bool loading;
  final AppError? error;

  DeviceHistoryState copyWith({
    DeviceReading? latest,
    List<DeviceReading>? readings,
    bool? loading,
    AppError? error,
    bool clearError = false,
  }) => DeviceHistoryState(
    latest: latest ?? this.latest,
    readings: readings ?? this.readings,
    loading: loading ?? this.loading,
    error: clearError ? null : error ?? this.error,
  );
}

/// The history of the device with that id.
final deviceHistoryControllerProvider = NotifierProvider.autoDispose
    .family<DeviceHistoryController, DeviceHistoryState, int>(
      DeviceHistoryController.new,
    );

/// Latest reading and full history of one device. Both come from the server on every refresh; the
/// history is not cached, so offline the screen keeps what it had and says so.
class DeviceHistoryController extends Notifier<DeviceHistoryState> {
  DeviceHistoryController(this.deviceId);

  final int deviceId;

  @override
  DeviceHistoryState build() {
    Future.microtask(refresh);
    return const DeviceHistoryState();
  }

  Future<void> refresh() async {
    final repository = ref.read(devicesRepositoryProvider);
    try {
      final history = await repository.history(deviceId);
      final latest = await repository.latestReading(deviceId);
      if (!ref.mounted) return;
      state = DeviceHistoryState(
        latest: latest,
        readings: history,
        loading: false,
      );
    } on AppException catch (e) {
      if (ref.mounted) state = state.copyWith(loading: false, error: e.error);
    }
  }

  void errorShown() => state = state.copyWith(clearError: true);
}

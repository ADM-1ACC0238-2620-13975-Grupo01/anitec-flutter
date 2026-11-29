// Feature context: the cache streams of several modules, joined for the veterinarian screens.

import 'dart:async';

import '../../activities/domain/activity.dart';
import '../../livestock/domain/livestock.dart';
import '../../sanitary/domain/health_event.dart';
import '../domain/vet_client.dart';
import '../domain/vet_scope.dart';

/// Emits a [VetData] each time one of the streams changes, once every one of them has answered.
/// Listening starts when the result is listened to and ends when it is cancelled.
Stream<VetData> watchVetData({
  required Stream<List<VetClient>> clients,
  required Stream<List<Herd>> herds,
  required Stream<List<Animal>> animals,
  required Stream<List<HealthEvent>> events,
  required Stream<List<Activity>> activities,
  required DateTime Function() today,
}) {
  late final StreamController<VetData> controller;
  final subscriptions = <StreamSubscription<Object?>>[];
  List<VetClient>? lastClients;
  List<Herd>? lastHerds;
  List<Animal>? lastAnimals;
  List<HealthEvent>? lastEvents;
  List<Activity>? lastActivities;

  void emit() {
    final c = lastClients;
    final h = lastHerds;
    final a = lastAnimals;
    final e = lastEvents;
    final act = lastActivities;
    if (c == null || h == null || a == null || e == null || act == null) {
      return;
    }
    controller.add(
      VetData(
        clients: c,
        herds: h,
        animals: a,
        events: e,
        activities: act,
        today: today(),
      ),
    );
  }

  StreamSubscription<T> listen<T>(Stream<T> stream, void Function(T) onData) =>
      stream.listen(onData, onError: controller.addError);

  controller = StreamController<VetData>(
    onListen: () {
      subscriptions.addAll([
        listen<List<VetClient>>(clients, (value) {
          lastClients = value;
          emit();
        }),
        listen<List<Herd>>(herds, (value) {
          lastHerds = value;
          emit();
        }),
        listen<List<Animal>>(animals, (value) {
          lastAnimals = value;
          emit();
        }),
        listen<List<HealthEvent>>(events, (value) {
          lastEvents = value;
          emit();
        }),
        listen<List<Activity>>(activities, (value) {
          lastActivities = value;
          emit();
        }),
      ]);
    },
    onCancel: () => Future.wait([for (final s in subscriptions) s.cancel()]),
  );
  return controller.stream;
}

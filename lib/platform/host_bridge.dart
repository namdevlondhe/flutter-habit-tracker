import 'dart:async';

import 'package:habits/platform/host_api.g.dart';

/// What the app needs from its host platform beyond Flutter itself.
abstract interface class HostBridge {
  /// Whether there is a home-screen widget to feed.
  bool get hasHomeWidget;

  Future<void> updateWidget(WidgetSnapshot snapshot);

  /// The taps on the home-screen widget that the app hasn't saved yet.
  Future<List<PendingCheckIn>> takePendingCheckIns();

  Future<void> setKeepScreenOn({required bool on});

  /// Fires when the widget queues taps while the app is running.
  Stream<void> get widgetTapsQueued;
}

/// The Android host, through the Pigeon channels in `pigeons/host_api.dart`.
final class AndroidHostBridge implements HostBridge, HabitsFlutterApi {
  new({HabitsHostApi? api}) : _api = api ?? HabitsHostApi() {
    HabitsFlutterApi.setUp(this);
  }

  final HabitsHostApi _api;
  final _pending = StreamController<void>.broadcast();

  @override
  bool get hasHomeWidget => true;

  @override
  Future<void> updateWidget(WidgetSnapshot snapshot) => _api.updateWidget(snapshot);

  @override
  Future<List<PendingCheckIn>> takePendingCheckIns() => _api.takePendingCheckIns();

  @override
  Future<void> setKeepScreenOn({required bool on}) => _api.setKeepScreenOn(on);

  @override
  Stream<void> get widgetTapsQueued => _pending.stream;

  @override
  void pendingCheckInsAdded() => _pending.add(null);
}

/// The web, and tests: no widget, and the screen-on flag is ignored.
final class NoHostBridge implements HostBridge {
  const new();

  @override
  bool get hasHomeWidget => false;

  @override
  Future<void> updateWidget(WidgetSnapshot snapshot) async {}

  @override
  Future<List<PendingCheckIn>> takePendingCheckIns() async => const [];

  @override
  Future<void> setKeepScreenOn({required bool on}) async {}

  @override
  Stream<void> get widgetTapsQueued => const Stream.empty();
}

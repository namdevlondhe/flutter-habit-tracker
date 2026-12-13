import 'dart:async';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habits/app/app.dart';
import 'package:habits/app/providers.dart';
import 'package:habits/data/database.dart';
import 'package:habits/data/habit_store.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/sample_data.dart';
import 'package:habits/features/workouts/timer_screen.dart';
import 'package:habits/platform/host_api.g.dart';
import 'package:habits/platform/host_bridge.dart';
import 'package:habits/platform/reminders.dart';
import 'package:material_ui/material_ui.dart';

/// Wednesday 9 December 2026, 08:00 local time.
final testNow = DateTime(2026, 12, 9, 8);
final testToday = Day.of(testNow);

/// The Android host, recorded.
final class FakeHostBridge implements HostBridge {
  final snapshots = <WidgetSnapshot>[];
  final queued = <PendingCheckIn>[];
  final keepScreenOn = <bool>[];
  final _taps = StreamController<void>.broadcast();

  /// Queues widget taps the way the Kotlin side does, and tells the app.
  void tapWidget(List<PendingCheckIn> taps) {
    queued.addAll(taps);
    _taps.add(null);
  }

  @override
  bool get hasHomeWidget => true;

  @override
  Future<void> updateWidget(WidgetSnapshot snapshot) async => snapshots.add(snapshot);

  @override
  Future<List<PendingCheckIn>> takePendingCheckIns() async {
    final taps = [...queued];
    queued.clear();
    return taps;
  }

  @override
  Future<void> setKeepScreenOn({required bool on}) async => keepScreenOn.add(on);

  @override
  Stream<void> get widgetTapsQueued => _taps.stream;
}

final class FakeReminders implements Reminders {
  List<ScheduledReminder>? scheduled;
  ReminderTexts? texts;
  final _responses = StreamController<ReminderResponse>.broadcast();

  void respond(ReminderResponse response) => _responses.add(response);

  @override
  bool get supported => true;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return allowed = true;
  }

  int permissionRequests = 0;
  bool allowed = false;

  @override
  Future<bool> permitted() async => allowed;

  bool exact = true;

  @override
  Future<bool> onTime() async => exact;

  @override
  Future<void> requestOnTime() async => exact = true;

  @override
  Future<void> replaceAll(List<ScheduledReminder> reminders, {required ReminderTexts texts}) async {
    scheduled = reminders;
    this.texts = texts;
  }

  @override
  Stream<ReminderResponse> get responses => _responses.stream;

  @override
  Future<ReminderResponse?> launchResponse() async => null;
}

/// An in-memory database whose streams close at once, so tests end cleanly.
AppDatabase memoryDatabase() =>
    AppDatabase(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));

/// A habit from the sample data, which keeps its ids.
Habit sampleHabit(String name) =>
    SampleData.generate(testToday).habits.firstWhere((h) => h.name == name);

/// Fills [db] with the sample history. Call it inside `tester.runAsync`.
Future<void> loadSample(AppDatabase db, {Day? today}) {
  final sample = SampleData.generate(today ?? testToday);
  return HabitStore(db)
      .replaceAll(habits: sample.habits, checkIns: sample.checkIns, workouts: sample.workouts);
}

/// Runs the whole app on a phone-sized screen with a pinned clock.
Future<void> pumpApp(
  WidgetTester tester,
  AppDatabase db, {
  HostBridge bridge = const NoHostBridge(),
  Reminders reminders = const NoReminders(),
  DateTime Function()? clock,
  Duration Function()? monotonic,
  Size size = const Size(411, 891),
}) async {
  tester.view
    ..physicalSize = size * 2
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        hostBridgeProvider.overrideWithValue(bridge),
        remindersProvider.overrideWithValue(reminders),
        clockProvider.overrideWithValue(clock ?? () => testNow),
        if (monotonic != null) monotonicClockProvider.overrideWithValue(monotonic),
      ],
      child: const HabitsApp(),
    ),
  );
  await settle(tester);
}

/// Lets database streams deliver and animations finish.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
}

/// Unmounts the app, so its timers stop, and closes the database.
Future<void> closeApp(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox());
  await db.close();
}

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habits/data/database.dart';
import 'package:habits/data/habit_store.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/habit_log.dart';
import 'package:habits/domain/settings.dart';
import 'package:habits/domain/workout.dart';
import 'package:habits/platform/host_bridge.dart';
import 'package:habits/platform/reminders.dart';

/// The database. Tests override it with an in-memory one.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

final storeProvider = Provider<HabitStore>((ref) => HabitStore(ref.watch(databaseProvider)));

/// The Android host on Android; overridden in `main`.
final hostBridgeProvider = Provider<HostBridge>((ref) => const NoHostBridge());

/// Notification reminders on Android; overridden in `main`.
final remindersProvider = Provider<Reminders>((ref) => const NoReminders());

/// Whether reminders can be shown. Re-read when the app resumes, since the
/// user may have changed it in Android settings.
final notificationsAllowedProvider = FutureProvider<bool>(
  (ref) => ref.watch(remindersProvider).permitted(),
);

/// Whether reminders arrive on time (exact alarms are allowed).
final onTimeRemindersProvider = FutureProvider<bool>(
  (ref) => ref.watch(remindersProvider).onTime(),
);

/// The wall clock. Tests pin it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The current day. It moves on at midnight, and is re-read when the app
/// returns to the foreground, since timers don't run while a phone sleeps.
final todayProvider = NotifierProvider<TodayNotifier, Day>(TodayNotifier.new);

final class TodayNotifier extends Notifier<Day> {
  Timer? _midnight;

  @override
  Day build() {
    ref.onDispose(() => _midnight?.cancel());
    final now = ref.watch(clockProvider)();
    _scheduleMidnight(now);
    return Day.of(now);
  }

  void refresh() {
    final now = ref.read(clockProvider)();
    _scheduleMidnight(now);
    final day = Day.of(now);
    if (day != state) state = day;
  }

  void _scheduleMidnight(DateTime now) {
    _midnight?.cancel();
    final tomorrow = Day.of(now).plusDays(1).toDateTime();
    _midnight = Timer(tomorrow.difference(now) + const Duration(seconds: 1), refresh);
  }
}

final habitsProvider = StreamProvider<List<Habit>>((ref) => ref.watch(storeProvider).watchHabits());

final checkInsProvider = StreamProvider<List<CheckIn>>(
  (ref) => ref.watch(storeProvider).watchCheckIns(),
);

/// Newest first.
final workoutsProvider = StreamProvider<List<Workout>>(
  (ref) => ref.watch(storeProvider).watchWorkouts(),
);

final settingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(storeProvider).watchSettings(),
);

/// The settings, or the defaults while they load.
final currentSettingsProvider = Provider<AppSettings>(
  (ref) => ref.watch(settingsProvider).value ?? const AppSettings(),
);

/// A log for every habit, archived ones included, in list order.
final logsProvider = Provider<AsyncValue<List<HabitLog>>>((ref) {
  final habits = ref.watch(habitsProvider);
  final checkIns = ref.watch(checkInsProvider);
  final workouts = ref.watch(workoutsProvider);
  for (final value in [habits, checkIns, workouts]) {
    if (value case AsyncError(:final error, :final stackTrace)) {
      return AsyncError(error, stackTrace);
    }
  }
  if (!habits.hasValue || !checkIns.hasValue || !workouts.hasValue) return const AsyncLoading();
  final byHabit = groupBy<CheckIn, int>(checkIns.requireValue, (c) => c.habitId);
  return AsyncData([
    for (final habit in habits.requireValue)
      HabitLog(habit, byHabit[habit.id] ?? const [], workouts: workouts.requireValue),
  ]);
});

/// Logs of the habits that aren't archived.
final activeLogsProvider = Provider<AsyncValue<List<HabitLog>>>(
  (ref) => ref.watch(logsProvider).whenData((logs) => [...logs.where((l) => !l.habit.archived)]),
);

/// The day the Today screen shows: today, unless the user picked another day.
final selectedDayProvider = NotifierProvider<SelectedDayNotifier, Day>(SelectedDayNotifier.new);

final class SelectedDayNotifier extends Notifier<Day> {
  Day? _picked;

  @override
  Day build() {
    final today = ref.watch(todayProvider);
    final picked = _picked;
    // A day picked in the past stays picked; "today" follows the clock.
    return picked != null && picked < today ? picked : today;
  }

  void select(Day day) {
    final today = ref.read(todayProvider);
    _picked = day < today ? day : null;
    state = day > today ? today : day;
  }
}

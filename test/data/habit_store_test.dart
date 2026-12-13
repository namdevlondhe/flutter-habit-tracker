import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habits/data/database.dart';
import 'package:habits/data/habit_store.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/sample_data.dart';
import 'package:habits/domain/settings.dart';
import 'package:habits/domain/workout.dart';

void main() {
  late AppDatabase db;
  late HabitStore store;
  final today = Day(2026, 12, 9);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = HabitStore(db);
  });

  tearDown(() => db.close());

  Habit habit(String name, {int id = 0}) => Habit(
    id: id,
    name: name,
    emoji: '✅',
    color: 0xFF43A047,
    kind: HabitKind.count,
    target: 8,
    unit: 'glasses',
    schedule: OnWeekdays(const [1, 3, 5]),
    reminder: const ClockTime(9, 15),
    startDay: today,
  );

  test('new habits go to the end of the list and round-trip every field', () async {
    final first = await store.saveHabit(habit('Water'));
    final second = await store.saveHabit(habit('Stretch'));
    final saved = await store.habit(second);
    expect(saved, habit('Stretch', id: second).copyWith(sortOrder: 1));

    await store.saveHabit(saved!.copyWith(name: 'Stretch more', reminder: () => null));
    await store.reorder([second, first]);
    final habits = await store.watchHabits().first;
    expect(habits.map((h) => (h.name, h.sortOrder, h.reminder)), [
      ('Stretch more', 0, null),
      ('Water', 1, const ClockTime(9, 15)),
    ]);
  });

  test('amounts are upserted, added atomically and removed at zero', () async {
    final id = await store.saveHabit(habit('Water'));
    await store.setAmount(id, today, 3);
    await store.setAmount(id, today, 5);
    await Future.wait([for (var i = 0; i < 3; i++) store.addAmount(id, today, 1)]);
    expect(await store.watchCheckIns().first, [CheckIn(habitId: id, day: today, amount: 8)]);

    expect(await store.addAmount(id, today, -20), 0);
    expect(await store.watchCheckIns().first, isEmpty);
  });

  test('a rest day keeps partial progress and unmarking tidies up', () async {
    final id = await store.saveHabit(habit('Water'));
    final yesterday = today.minusDays(1);
    await store.setAmount(id, today, 2);
    await store.setSkipped(id, today, skipped: true);
    await store.setSkipped(id, yesterday, skipped: true);
    expect(
      await store.watchCheckIns().first,
      unorderedEquals([
        CheckIn(habitId: id, day: today, amount: 2, skipped: true),
        CheckIn(habitId: id, day: yesterday, skipped: true),
      ]),
    );

    await store.setSkipped(id, today, skipped: false);
    await store.setSkipped(id, yesterday, skipped: false);
    expect(await store.watchCheckIns().first, [CheckIn(habitId: id, day: today, amount: 2)]);

    // Logging progress on a rest day ends the rest day.
    await store.setSkipped(id, today, skipped: true);
    await store.setAmount(id, today, 3);
    expect((await store.watchCheckIns().first).single.skipped, isFalse);
  });

  test('deleting a habit deletes its check-ins', () async {
    final keep = await store.saveHabit(habit('Keep'));
    final drop = await store.saveHabit(habit('Drop'));
    await store.setAmount(keep, today, 1);
    await store.setAmount(drop, today, 1);
    await store.deleteHabit(drop);
    expect((await store.watchCheckIns().first).map((c) => c.habitId), [keep]);
  });

  test('archiving hides nothing in the store; screens decide', () async {
    final id = await store.saveHabit(habit('Old'));
    await store.setArchived(id, archived: true);
    expect((await store.habit(id))!.archived, isTrue);
  });

  test('workouts come newest first with their local start time', () async {
    final morning = DateTime(2026, 12, 8, 7, 5);
    final evening = DateTime(2026, 12, 8, 18, 30);
    final early = await store.saveWorkout(
      Workout(type: WorkoutType.run, startedAt: morning, duration: const Duration(minutes: 31)),
    );
    await store.saveWorkout(
      Workout(
        type: WorkoutType.hiit,
        startedAt: evening,
        duration: const Duration(minutes: 4),
        rounds: 8,
        note: 'Tabata',
      ),
    );
    final workouts = await store.watchWorkouts().first;
    expect(workouts.map((w) => (w.startedAt, w.type, w.rounds, w.note)), [
      (evening, WorkoutType.hiit, 8, 'Tabata'),
      (morning, WorkoutType.run, null, ''),
    ]);
    await store.deleteWorkout(early);
    expect(await store.watchWorkouts().first, hasLength(1));
  });

  test('settings start at the defaults and are saved as one row', () async {
    expect(await store.watchSettings().first, const AppSettings());
    const changed = AppSettings(
      theme: ThemePreference.dark,
      dynamicColor: false,
      firstWeekday: DateTime.sunday,
      weightKg: 72.5,
      remindersOn: false,
    );
    await store.saveSettings(changed);
    await store.saveSettings(changed);
    expect(await store.watchSettings().first, changed);
  });

  test('streams update after writes', () async {
    final updates = store.watchHabits().map((h) => h.length);
    final expectation = expectLater(updates, emitsInOrder([0, 1, 2]));
    await pumpEventQueue();
    await store.saveHabit(habit('A'));
    await pumpEventQueue();
    await store.saveHabit(habit('B'));
    await expectation;
  });

  test('replaceAll loads the sample data in one go', () async {
    await store.saveHabit(habit('Will be replaced'));
    final sample = SampleData.generate(today);
    await store.replaceAll(
      habits: sample.habits,
      checkIns: sample.checkIns,
      workouts: sample.workouts,
    );
    expect(await store.watchHabits().first, sample.habits);
    expect((await store.watchCheckIns().first).toSet(), sample.checkIns.toSet());
    expect(await store.watchWorkouts().first, hasLength(sample.workouts.length));
  });
}

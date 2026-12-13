import 'package:flutter_test/flutter_test.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/habit_log.dart';
import 'package:habits/domain/workout.dart';

/// Wednesday 9 December 2026. Weeks start on Monday 7 December.
final today = Day(2026, 12, 9);

Habit habit({
  Schedule schedule = const Daily(),
  HabitKind kind = HabitKind.check,
  int target = 1,
  Day? start,
  bool linkWorkouts = false,
}) => Habit(
  id: 1,
  name: 'Test',
  emoji: '✅',
  color: 0xFF000000,
  schedule: schedule,
  kind: kind,
  target: target,
  startDay: start ?? today.minusDays(30),
  linkWorkouts: linkWorkouts,
);

CheckIn done(Day day, [int amount = 1]) => CheckIn(habitId: 1, day: day, amount: amount);

CheckIn skip(Day day) => CheckIn(habitId: 1, day: day, skipped: true);

/// Check-ins for the days [first] to [last] days before today, except [except].
List<CheckIn> doneDaysAgo(int first, int last, {Set<int> except = const {}}) => [
  for (var ago = first; ago >= last; ago--)
    if (!except.contains(ago)) done(today.minusDays(ago)),
];

void main() {
  group('daily streak', () {
    test('counts done days in a row and keeps an open today pending', () {
      final log = HabitLog(habit(start: today.minusDays(9)), doneDaysAgo(9, 1, except: {6}));
      final streak = log.streak(today);
      expect(streak, const Streak(current: 5, best: 5, unit: StreakUnit.days, pending: true));
      expect(streak.atRisk, isTrue);
    });

    test('grows when today is done', () {
      final log = HabitLog(habit(start: today.minusDays(9)), doneDaysAgo(9, 0, except: {6}));
      expect(
        log.streak(today),
        const Streak(current: 6, best: 6, unit: StreakUnit.days, pending: false),
      );
    });

    test('a missed day resets it but the best streak stays', () {
      final log = HabitLog(habit(start: today.minusDays(9)), doneDaysAgo(9, 2));
      final streak = log.streak(today);
      expect(streak.current, 0);
      expect(streak.best, 8);
      expect(streak.atRisk, isFalse);
    });

    test('a skipped day neither counts nor breaks it', () {
      final log = HabitLog(habit(start: today.minusDays(5)), [
        ...doneDaysAgo(5, 1, except: {3}),
        skip(today.minusDays(3)),
      ]);
      expect(log.streak(today).current, 4);
    });

    test('days the habit is not due are ignored', () {
      // Monday, Wednesday and Friday. Today is a Wednesday.
      final log = HabitLog(
        habit(schedule: OnWeekdays(const [1, 3, 5]), start: Day(2026, 11, 30)),
        [Day(2026, 11, 30), Day(2026, 12, 2), Day(2026, 12, 4), Day(2026, 12, 7)].map(done),
      );
      expect(
        log.streak(today),
        const Streak(current: 4, best: 4, unit: StreakUnit.days, pending: true),
      );
    });

    test('is empty before the habit starts', () {
      expect(HabitLog(habit(start: today.plusDays(1)), const []).streak(today), Streak.none);
    });
  });

  group('weekly streak', () {
    final threeTimes = TimesPerWeek(3);

    test('counts weeks that met the target and keeps a reachable week pending', () {
      final log = HabitLog(habit(schedule: threeTimes, start: Day(2026, 11, 23)), [
        ...[23, 25, 27].map((d) => done(Day(2026, 11, d))),
        ...[30].map((d) => done(Day(2026, 11, d))),
        ...[1, 2, 3].map((d) => done(Day(2026, 12, d))),
        done(Day(2026, 12, 7)),
      ]);
      expect(
        log.streak(today),
        const Streak(current: 2, best: 2, unit: StreakUnit.weeks, pending: true),
      );
      expect(log.weekProgress(today), (done: 1, target: 3));
    });

    test('breaks as soon as the week can no longer be met', () {
      final log = HabitLog(habit(schedule: threeTimes, start: Day(2026, 11, 30)), [
        ...[1, 2, 3].map((d) => done(Day(2026, 12, d))),
        done(Day(2026, 12, 7)),
      ]);
      final sunday = Day(2026, 12, 13);
      expect(
        log.streak(sunday),
        const Streak(current: 0, best: 1, unit: StreakUnit.weeks, pending: false),
      );
    });

    test('a habit started mid-week needs only the days left that week', () {
      final log = HabitLog(habit(schedule: threeTimes, start: Day(2026, 12, 5)), [
        done(Day(2026, 12, 5)),
        done(Day(2026, 12, 6)),
      ]);
      expect(log.streak(today).current, 1);
    });

    test('skipped days lower that week’s target', () {
      final log = HabitLog(habit(schedule: threeTimes, start: Day(2026, 11, 30)), [
        for (final d in [30]) skip(Day(2026, 11, d)),
        for (final d in [1, 2, 3, 4]) skip(Day(2026, 12, d)),
        done(Day(2026, 12, 5)),
        done(Day(2026, 12, 6)),
      ]);
      expect(log.streak(today).current, 1);
    });

    test('can start the week on Sunday', () {
      // With Sunday weeks, Sunday 6 December belongs to the current week.
      final log = HabitLog(habit(schedule: TimesPerWeek(1), start: Day(2026, 11, 29)), [
        done(Day(2026, 12, 6)),
      ]);
      expect(log.streak(today, firstWeekday: DateTime.sunday).current, 1);
      expect(log.weekProgress(today, firstWeekday: DateTime.sunday), (done: 1, target: 1));
      expect(log.weekProgress(today), (done: 0, target: 1));
    });
  });

  group('amounts', () {
    test('workout minutes count towards a linked minutes habit', () {
      final yesterday = today.minusDays(1);
      Workout workout(int minutes, [Day? day]) => Workout(
        type: WorkoutType.run,
        startedAt: (day ?? yesterday).toDateTime().add(const Duration(hours: 7)),
        duration: Duration(minutes: minutes),
      );
      final linked = habit(kind: HabitKind.minutes, target: 30, linkWorkouts: true);
      final workouts = [workout(20), workout(15), workout(20, today)];
      final log = HabitLog(linked, [done(today, 10)], workouts: workouts);
      expect(log.amountOn(yesterday), 35);
      expect(log.isDone(yesterday), isTrue);
      expect(log.workoutMinutesOn(today), 20);
      expect(log.manualAmountOn(today), 10);
      expect(log.isDone(today), isTrue);

      final unlinked = HabitLog(linked.copyWith(linkWorkouts: false), const [], workouts: workouts);
      expect(unlinked.amountOn(yesterday), 0);
    });

    test('a count habit is done at its target', () {
      final log = HabitLog(habit(kind: HabitKind.count, target: 8), [done(today, 7)]);
      expect(log.isDone(today), isFalse);
      expect(HabitLog(log.habit, [done(today, 8)]).isDone(today), isTrue);
    });

    test('ignores check-ins of other habits', () {
      final log = HabitLog(habit(), [CheckIn(habitId: 2, day: today, amount: 1)]);
      expect(log.isDone(today), isFalse);
    });
  });

  test('marks each kind of day', () {
    final weekdays = habit(
      schedule: OnWeekdays(const [1, 3, 5]),
      kind: HabitKind.count,
      target: 8,
      start: Day(2026, 11, 30),
    );
    final log = HabitLog(weekdays, [
      done(Day(2026, 11, 30), 8),
      done(Day(2026, 12, 2), 3),
      skip(Day(2026, 12, 4)),
    ]);
    expect(log.markOn(Day(2026, 11, 29), today), DayMark.outside);
    expect(log.markOn(Day(2026, 11, 30), today), DayMark.done);
    expect(log.markOn(Day(2026, 12, 1), today), DayMark.notDue);
    expect(log.markOn(Day(2026, 12, 2), today), DayMark.partial);
    expect(log.markOn(Day(2026, 12, 4), today), DayMark.skipped);
    expect(log.markOn(Day(2026, 12, 7), today), DayMark.missed);
    expect(log.markOn(today, today), DayMark.open);
    expect(log.markOn(today.plusDays(1), today), DayMark.outside);
  });

  test('a done day is never shown as skipped', () {
    final log = HabitLog(habit(), [CheckIn(habitId: 1, day: today, amount: 1, skipped: true)]);
    expect(log.isSkipped(today), isFalse);
    expect(log.markOn(today, today), DayMark.done);
  });

  group('completion rate', () {
    test('leaves out skipped days and an open today', () {
      final log = HabitLog(habit(start: today.minusDays(9)), [
        ...doneDaysAgo(9, 1, except: {6, 4}),
        skip(today.minusDays(4)),
      ]);
      expect(log.completionRate(today.minusDays(100), today, today), 7 / 8);
      expect(log.completionRate(today.minusDays(2), today.minusDays(1), today), 1);
    });

    test('is null when nothing was due yet', () {
      expect(HabitLog(habit(start: today), const []).completionRate(today, today, today), isNull);
    });

    test('counts weeks for weekly habits', () {
      final log = HabitLog(habit(schedule: TimesPerWeek(2), start: Day(2026, 11, 23)), [
        done(Day(2026, 11, 24)),
        done(Day(2026, 11, 26)),
        done(Day(2026, 12, 1)),
      ]);
      // Met in the week of 23 November, missed in the week of 30 November;
      // the current week is still open and not counted.
      expect(log.completionRate(Day(2026, 11, 23), today, today), 0.5);
    });
  });
}

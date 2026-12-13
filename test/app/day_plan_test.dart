import 'package:flutter_test/flutter_test.dart';
import 'package:habits/app/day_plan.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/habit_log.dart';

void main() {
  // Wednesday.
  final today = Day(2026, 12, 9);
  var nextId = 1;

  HabitLog log(
    Schedule schedule, {
    List<(Day, int)> amounts = const [],
    List<Day> skipped = const [],
    int target = 1,
    Day? startDay,
  }) {
    final id = nextId++;
    return HabitLog(
      Habit(
        id: id,
        name: 'Habit $id',
        emoji: '✅',
        color: 0xFF43A047,
        kind: target == 1 ? .check : .count,
        target: target,
        schedule: schedule,
        startDay: startDay ?? today.minusDays(60),
      ),
      [
        for (final (day, amount) in amounts) CheckIn(habitId: id, day: day, amount: amount),
        for (final day in skipped) CheckIn(habitId: id, day: day, skipped: true),
      ],
    );
  }

  test('habits due today come first; the rest are listed apart', () {
    final daily = log(const Daily());
    final fridays = log(OnWeekdays(const {DateTime.friday}));
    final wednesdays = log(OnWeekdays(const {DateTime.wednesday}));
    final plan = planDay([daily, fridays, wednesdays], today, today);
    expect([for (final i in plan.due) i.habit], [daily.habit, wednesdays.habit]);
    expect([for (final i in plan.others) i.habit], [fridays.habit]);
  });

  test('a habit logged on a day it is not due moves into the list for that day', () {
    final fridays = log(OnWeekdays(const {DateTime.friday}), amounts: [(today, 1)]);
    expect(planDay([fridays], today, today).due.single.done, isTrue);
  });

  test('a weekly habit is due until the target is met, and stays on the days it was done', () {
    final monday = Day(2026, 12, 7);
    final tuesday = Day(2026, 12, 8);
    final weekly = log(TimesPerWeek(2), amounts: [(monday, 1), (tuesday, 1)]);
    expect(planDay([weekly], today, today).others, hasLength(1));
    expect(planDay([weekly], tuesday, today).due.single.week, (done: 2, target: 2));
    final half = log(TimesPerWeek(2), amounts: [(monday, 1)]);
    expect(planDay([half], today, today).due, hasLength(1));
  });

  test('habits that have not started are hidden', () {
    final later = log(const Daily(), startDay: today.plusDays(1));
    final plan = planDay([later], today, today);
    expect(plan.due, isEmpty);
    expect(plan.others, isEmpty);
  });

  test('counts, progress and rest days', () {
    final water = log(const Daily(), target: 8, amounts: [(today, 6)]);
    final done = log(const Daily(), amounts: [(today, 1)]);
    final rest = log(const Daily(), skipped: [today]);
    final plan = planDay([water, done, rest], today, today);
    expect(plan.doneCount, 1);
    expect(plan.finishedCount, 2);
    expect(plan.allDone, isFalse);
    expect(plan.due.first.progress, 0.75);
    expect(plan.due.first.streak.pending, isTrue);

    final finished = planDay([done, rest], today, today);
    expect(finished.allDone, isTrue);
    expect(planDay(const [], today, today).allDone, isFalse);
  });
}

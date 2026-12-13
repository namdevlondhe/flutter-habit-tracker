import 'package:flutter_test/flutter_test.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/habit_log.dart';
import 'package:habits/domain/insights.dart';

final today = Day(2026, 12, 9);

Habit habit(int id, Schedule schedule) => Habit(
  id: id,
  name: 'Habit $id',
  emoji: '✅',
  color: 0xFF000000,
  schedule: schedule,
  startDay: Day(2026, 11, 30),
);

void main() {
  final daily = habit(1, const Daily());
  final mondays = habit(2, OnWeekdays(const [DateTime.monday]));
  final weekly = habit(3, TimesPerWeek(2));
  final monday = Day(2026, 12, 7);

  test('scores due habits, with weekly habits as a bonus on done days', () {
    final logs = [
      HabitLog(daily, [CheckIn(habitId: 1, day: monday, amount: 1)]),
      HabitLog(mondays, const []),
      HabitLog(weekly, [CheckIn(habitId: 3, day: monday, amount: 1)]),
    ];
    expect(scoreOn(logs, monday, today), const DayScore(2, 3));
    expect(scoreOn(logs, monday.plusDays(1), today), const DayScore(0, 1));
    expect(scoreOn(logs, Day(2026, 11, 29), today), DayScore.empty);
    expect(scoreOn(logs, today.plusDays(1), today), DayScore.empty);
  });

  test('an open today and a skipped day are not held against the score', () {
    final logs = [
      HabitLog(daily, const []),
      HabitLog(habit(4, const Daily()), [CheckIn(habitId: 4, day: monday, skipped: true)]),
    ];
    expect(scoreOn(logs, today, today), DayScore.empty);
    expect(scoreOn(logs, monday, today), const DayScore(0, 1));
  });

  test('summarizes rates, perfect days and the best weekday', () {
    final logs = [
      HabitLog(daily, [
        for (final day in Day(2026, 11, 30).through(Day(2026, 12, 8)))
          if (day.weekday != DateTime.tuesday) CheckIn(habitId: 1, day: day, amount: 1),
      ]),
    ];
    final summary = summarize(scoresBetween(logs, Day(2026, 11, 30), today, today));
    // Nine finished days, two of them Tuesdays.
    expect(summary.checkIns, 7);
    expect(summary.perfectDays, 7);
    expect(summary.rate, 7 / 9);
    expect(summary.weekdayRates[DateTime.tuesday - 1], 0);
    expect(summary.weekdayRates[DateTime.monday - 1], 1);
    // Wednesday 2 December was done; today, also a Wednesday, is still open.
    expect(summary.weekdayRates[DateTime.wednesday - 1], 1);
    expect(summary.bestWeekday, DateTime.monday);
  });

  test('an empty range has no rate', () {
    final summary = summarize(const {});
    expect(summary.rate, isNull);
    expect(summary.bestWeekday, isNull);
  });
}

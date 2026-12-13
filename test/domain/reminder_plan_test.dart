import 'package:flutter_test/flutter_test.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/habit_log.dart';
import 'package:habits/domain/reminder_plan.dart';

void main() {
  // Wednesday.
  final today = Day(2026, 12, 9);
  DateTime at(int hour, [int minute = 0]) => DateTime(2026, 12, 9, hour, minute);

  Habit habit({
    Schedule schedule = const Daily(),
    ClockTime? reminder = const ClockTime(9, 0),
    HabitKind kind = HabitKind.check,
    int target = 1,
    Day? startDay,
    bool archived = false,
  }) => Habit(
    id: 3,
    name: 'Stretch',
    emoji: '🧘',
    color: 0xFF43A047,
    kind: kind,
    target: target,
    schedule: schedule,
    reminder: reminder,
    startDay: startDay ?? today.minusDays(30),
    archived: archived,
  );

  HabitLog log(Habit habit, [List<CheckIn> checkIns = const []]) => HabitLog(habit, checkIns);

  test('no reminder time, or an archived habit, plans nothing', () {
    expect(planReminders(log(habit(reminder: null)), at(8)), isEmpty);
    expect(planReminders(log(habit(archived: true)), at(8)), isEmpty);
  });

  test('a daily reminder starts today while its time is ahead and the habit is open', () {
    final [plan] = planReminders(log(habit()), at(8));
    expect(
      plan,
      ReminderPlan(id: 24, habitId: 3, first: today, time: const ClockTime(9, 0), repeat: .daily),
    );
    expect(plan.firstAt, DateTime(2026, 12, 9, 9));
  });

  test(
    'a daily reminder moves to tomorrow once its time passed, or the habit is done or rested',
    () {
      expect(planReminders(log(habit()), at(9)).single.first, today.plusDays(1));
      final done = CheckIn(habitId: 3, day: today, amount: 1);
      expect(planReminders(log(habit(), [done]), at(8)).single.first, today.plusDays(1));
      final rest = CheckIn(habitId: 3, day: today, skipped: true);
      expect(planReminders(log(habit(), [rest]), at(8)).single.first, today.plusDays(1));
    },
  );

  test('a partly done count habit is still reminded today', () {
    final some = CheckIn(habitId: 3, day: today, amount: 3);
    final plan = planReminders(log(habit(kind: .count, target: 8), [some]), at(8)).single;
    expect(plan.first, today);
  });

  test('a habit that starts later is first reminded on its first day', () {
    final later = today.plusDays(5);
    expect(planReminders(log(habit(startDay: later)), at(20)).single.first, later);
  });

  test('weekday habits get one weekly reminder per weekday, with stable ids', () {
    final plans = planReminders(
      log(
        habit(schedule: OnWeekdays(const {DateTime.friday, DateTime.monday, DateTime.wednesday})),
      ),
      at(10),
    );
    expect(
      [for (final p in plans) (p.id, p.first, p.repeat)],
      [
        (25, Day(2026, 12, 14), ReminderRepeat.weekly), // Monday
        (27, Day(2026, 12, 16), ReminderRepeat.weekly), // Wednesday: today's time has passed
        (29, Day(2026, 12, 11), ReminderRepeat.weekly), // Friday
      ],
    );
  });

  test('a weekly target that is met waits for next week', () {
    final weekly = habit(schedule: TimesPerWeek(2));
    final done = [
      CheckIn(habitId: 3, day: Day(2026, 12, 7), amount: 1),
      CheckIn(habitId: 3, day: Day(2026, 12, 8), amount: 1),
    ];
    expect(planReminders(log(weekly, done.take(1).toList()), at(8)).single.first, today);
    expect(planReminders(log(weekly, done), at(8)).single.first, Day(2026, 12, 14));
    // A week starting on Sunday ends a day earlier.
    expect(
      planReminders(log(weekly, done), at(8), firstWeekday: DateTime.sunday).single.first,
      Day(2026, 12, 13),
    );
  });

  test('"Done" from a reminder fills the target and keeps extra amounts', () {
    final count = habit(kind: .count, target: 8);
    expect(doneAmount(count, 3), 8);
    expect(doneAmount(count, 10), 10);
  });
}

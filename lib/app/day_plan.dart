import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/habit_log.dart';

/// One habit on one day, as the Today screen shows it.
final class DayItem {
  new(this.log, this.day, this.today, {required int firstWeekday})
    : amount = log.amountOn(day),
      done = log.isDone(day),
      skipped = log.isSkipped(day),
      streak = log.streak(today, firstWeekday: firstWeekday),
      week = log.weekProgress(day, firstWeekday: firstWeekday);

  final HabitLog log;
  final Day day;
  final Day today;
  final int amount;
  final bool done;
  final bool skipped;
  final Streak streak;

  /// For weekly habits: progress in [day]'s week.
  final WeekProgress week;

  Habit get habit => log.habit;

  /// 0 to 1 towards today's target.
  double get progress => habit.target == 0 ? 1 : (amount / habit.target).clamp(0, 1).toDouble();
}

/// The habits for one day: the ones due, and the rest.
final class DayPlan {
  const new({required this.day, required this.due, required this.others});

  final Day day;

  /// Due on [day], in list order. A weekly habit is due until its week's
  /// target is met, and stays here on the days it was done.
  final List<DayItem> due;

  /// Not due on [day]: other weekdays, or weekly targets already met.
  final List<DayItem> others;

  int get doneCount => due.where((i) => i.done).length;

  /// Rest days count as finished.
  int get finishedCount => due.where((i) => i.done || i.skipped).length;

  bool get allDone => due.isNotEmpty && finishedCount == due.length;
}

DayPlan planDay(List<HabitLog> logs, Day day, Day today, {int firstWeekday = DateTime.monday}) {
  final due = <DayItem>[];
  final others = <DayItem>[];
  for (final log in logs) {
    if (day < log.habit.startDay) continue;
    final item = DayItem(log, day, today, firstWeekday: firstWeekday);
    final isDue = switch (log.habit.schedule) {
      TimesPerWeek() => item.done || item.week.done < item.week.target,
      final schedule => schedule.isDueOn(day) || item.amount > 0,
    };
    (isDue ? due : others).add(item);
  }
  return DayPlan(day: day, due: due, others: others);
}

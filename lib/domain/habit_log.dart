import 'dart:math';

import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/workout.dart';
import 'package:meta/meta.dart';

/// What a calendar shows for one habit on one day.
enum DayMark {
  /// The target was reached.
  done,

  /// Some progress, short of the target.
  partial,

  /// Marked as a rest day.
  skipped,

  /// Due and not done, and the day is over.
  missed,

  /// Due today and not done yet.
  open,

  /// Not a day this habit is due, and nothing was logged.
  notDue,

  /// Before the habit started, or in the future.
  outside,
}

/// How a streak is counted: daily and fixed-weekday habits count days, weekly
/// targets count weeks.
enum StreakUnit { days, weeks }

/// A habit's streaks on a given day.
@immutable
final class Streak {
  const new({required this.current, required this.best, required this.unit, required this.pending});

  static const none = Streak(current: 0, best: 0, unit: StreakUnit.days, pending: false);

  /// Due days (or weeks) done in a row, up to today.
  final int current;
  final int best;
  final StreakUnit unit;

  /// Today's (or this week's) target is still open: the streak isn't broken
  /// yet, but will be if the target is missed.
  final bool pending;

  /// A running streak that today's target still has to keep alive.
  bool get atRisk => pending && current > 0;

  @override
  bool operator ==(Object other) =>
      other is Streak &&
      other.current == current &&
      other.best == best &&
      other.unit == unit &&
      other.pending == pending;

  @override
  int get hashCode => Object.hash(current, best, unit, pending);

  @override
  String toString() => 'Streak($current, best $best ${unit.name}${pending ? ', pending' : ''})';
}

/// Progress towards a weekly target.
typedef WeekProgress = ({int done, int target});

/// One habit's daily amounts. For a minutes habit linked to workouts, the
/// minutes of each workout are added to the day it started.
final class HabitLog {
  new(this.habit, Iterable<CheckIn> checkIns, {Iterable<Workout> workouts = const []}) {
    for (final checkIn in checkIns) {
      if (checkIn.habitId != habit.id) continue;
      if (checkIn.skipped) _skipped.add(checkIn.day);
      if (checkIn.amount > 0) _manual[checkIn.day] = checkIn.amount;
    }
    if (habit.kind == HabitKind.minutes && habit.linkWorkouts) {
      for (final workout in workouts) {
        _workoutMinutes.update(
          workout.day,
          (minutes) => minutes + workout.minutes,
          ifAbsent: () => workout.minutes,
        );
      }
    }
  }

  final Habit habit;
  final _manual = <Day, int>{};
  final _workoutMinutes = <Day, int>{};
  final _skipped = <Day>{};

  /// The amount logged by hand on [day].
  int manualAmountOn(Day day) => _manual[day] ?? 0;

  /// Minutes that workouts added on [day].
  int workoutMinutesOn(Day day) => _workoutMinutes[day] ?? 0;

  int amountOn(Day day) => manualAmountOn(day) + workoutMinutesOn(day);

  bool isDone(Day day) => habit.isDone(amountOn(day));

  /// A done day is never a skipped day, even if it was marked as one first.
  bool isSkipped(Day day) => _skipped.contains(day) && !isDone(day);

  DayMark markOn(Day day, Day today) {
    if (day < habit.startDay || day > today) return DayMark.outside;
    if (isDone(day)) return DayMark.done;
    if (isSkipped(day)) return DayMark.skipped;
    if (amountOn(day) > 0) return DayMark.partial;
    if (!habit.schedule.isDueOn(day)) return DayMark.notDue;
    return day == today ? DayMark.open : DayMark.missed;
  }

  /// Days done in [first]..[last].
  int doneBetween(Day first, Day last) => first.through(last).where(isDone).length;

  Streak streak(Day today, {int firstWeekday = DateTime.monday}) => switch (habit.schedule) {
    TimesPerWeek(:final times) => _weeklyStreak(times, today, firstWeekday),
    _ => _dailyStreak(today),
  };

  Streak _dailyStreak(Day today) {
    var run = 0;
    var best = 0;
    var pending = false;
    if (habit.startDay > today) return Streak.none;
    for (final day in habit.startDay.through(today)) {
      if (!habit.schedule.isDueOn(day) || isSkipped(day)) continue;
      if (isDone(day)) {
        best = max(best, ++run);
      } else if (day == today) {
        pending = true;
      } else {
        run = 0;
      }
    }
    return Streak(current: run, best: best, unit: StreakUnit.days, pending: pending);
  }

  Streak _weeklyStreak(int times, Day today, int firstWeekday) {
    var run = 0;
    var best = 0;
    var pending = false;
    if (habit.startDay > today) {
      return const Streak(current: 0, best: 0, unit: StreakUnit.weeks, pending: false);
    }
    for (
      var week = habit.startDay.startOfWeek(firstWeekday);
      week <= today;
      week = week.plusDays(7)
    ) {
      final (:done, :target) = _week(week, times, today);
      if (target == 0) continue;
      if (done >= target) {
        best = max(best, ++run);
      } else if (today <= week.plusDays(6) && done + _openDays(today, week.plusDays(6)) >= target) {
        pending = true;
      } else {
        run = 0;
      }
    }
    return Streak(current: run, best: best, unit: StreakUnit.weeks, pending: pending);
  }

  /// Progress in the week that holds [today], for a weekly habit.
  WeekProgress weekProgress(Day today, {int firstWeekday = DateTime.monday}) =>
      switch (habit.schedule) {
        TimesPerWeek(:final times) => _week(today.startOfWeek(firstWeekday), times, today),
        _ => (done: 0, target: 0),
      };

  /// Days done in the week from [weekStart], and the target for that week.
  /// The target drops when the habit started mid-week or days were skipped,
  /// so a holiday doesn't break a weekly streak.
  WeekProgress _week(Day weekStart, int times, Day today) {
    final days = weekStart.through(weekStart.plusDays(6)).where((d) => d >= habit.startDay);
    final open = days.where((d) => !isSkipped(d)).length;
    final done = days.where((d) => d <= today && isDone(d)).length;
    return (done: done, target: min(times, open));
  }

  int _openDays(Day today, Day weekEnd) =>
      today.through(weekEnd).where((d) => !isDone(d) && !isSkipped(d)).length;

  /// Share of due days in [first]..[last] that were done, or null when no day
  /// in that range was due yet. Skipped days are left out, and so is today
  /// while it is still open. Weekly habits count weeks that met the target.
  double? completionRate(Day first, Day last, Day today, {int firstWeekday = DateTime.monday}) {
    final from = first < habit.startDay ? habit.startDay : first;
    final to = last > today ? today : last;
    if (from > to) return null;
    var due = 0;
    var done = 0;
    switch (habit.schedule) {
      case TimesPerWeek(:final times):
        for (var week = from.startOfWeek(firstWeekday); week <= to; week = week.plusDays(7)) {
          final progress = _week(week, times, today);
          if (progress.target == 0) continue;
          final met = progress.done >= progress.target;
          if (!met && week.plusDays(6) >= today) continue;
          due++;
          if (met) done++;
        }
      case Daily() || OnWeekdays():
        for (final day in from.through(to)) {
          if (!habit.schedule.isDueOn(day) || isSkipped(day)) continue;
          if (day == today && !isDone(day)) continue;
          due++;
          if (isDone(day)) done++;
        }
    }
    return due == 0 ? null : done / due;
  }
}

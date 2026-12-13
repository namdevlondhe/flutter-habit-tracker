import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/habit_log.dart';
import 'package:meta/meta.dart';

enum ReminderRepeat {
  /// Every day at the same time.
  daily,

  /// Every week on the same weekday and time.
  weekly,
}

/// One repeating notification for a habit.
///
/// The platform can only repeat a notification from its first date on, so
/// the first date carries the smarts: a habit already done today is not
/// reminded about again until its next due day. The app re-plans whenever
/// check-ins change.
@immutable
final class ReminderPlan {
  const new({
    required this.id,
    required this.habitId,
    required this.first,
    required this.time,
    required this.repeat,
  });

  /// Stable for the habit and weekday, so plans can be replaced in place.
  final int id;
  final int habitId;
  final Day first;
  final ClockTime time;
  final ReminderRepeat repeat;

  /// Local time of the first notification.
  DateTime get firstAt => DateTime(first.year, first.month, first.day, time.hour, time.minute);

  @override
  bool operator ==(Object other) =>
      other is ReminderPlan &&
      other.id == id &&
      other.habitId == habitId &&
      other.first == first &&
      other.time == time &&
      other.repeat == repeat;

  @override
  int get hashCode => Object.hash(id, habitId, first, time, repeat);

  @override
  String toString() => 'ReminderPlan($id, habit $habitId, from $first at $time, ${repeat.name})';
}

/// The notifications for [log]'s habit, as of [now] (local time).
List<ReminderPlan> planReminders(HabitLog log, DateTime now, {int firstWeekday = DateTime.monday}) {
  final habit = log.habit;
  final time = habit.reminder;
  if (time == null || habit.archived) return const [];
  final today = Day.of(now);
  final start = habit.startDay > today ? habit.startDay : today;
  final nowTime = ClockTime(now.hour, now.minute);

  /// Whether [day]'s notification is still worth sending.
  bool open(Day day) {
    return day != today || (nowTime.compareTo(time) < 0 && !log.isDone(day) && !log.isSkipped(day));
  }

  switch (habit.schedule) {
    case OnWeekdays(:final weekdays):
      return [
        for (final weekday in weekdays.toList()..sort())
          ReminderPlan(
            id: habit.id * 8 + weekday,
            habitId: habit.id,
            first: _firstOn(start, weekday, open),
            time: time,
            repeat: ReminderRepeat.weekly,
          ),
      ];
    case TimesPerWeek():
      // Once this week's target is met, wait for the next week.
      final (:done, :target) = log.weekProgress(today, firstWeekday: firstWeekday);
      final from = done >= target && target > 0
          ? today.startOfWeek(firstWeekday).plusDays(7)
          : start;
      return [_daily(habit, from < start ? start : from, time, open)];
    case Daily():
      return [_daily(habit, start, time, open)];
  }
}

ReminderPlan _daily(Habit habit, Day from, ClockTime time, bool Function(Day) open) => ReminderPlan(
  id: habit.id * 8,
  habitId: habit.id,
  first: open(from) ? from : from.plusDays(1),
  time: time,
  repeat: ReminderRepeat.daily,
);

Day _firstOn(Day from, int weekday, bool Function(Day) open) {
  var day = from.plusDays((weekday - from.weekday) % 7);
  if (!open(day)) day = day.plusDays(7);
  return day;
}

/// When a reminder's "Done" button is pressed: the amount that marks the
/// habit done, keeping anything already logged above the target.
int doneAmount(Habit habit, int current) => current >= habit.target ? current : habit.target;

import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit_log.dart';
import 'package:meta/meta.dart';

/// How many habits were due and done on one day, across all habits.
@immutable
final class DayScore {
  const new(this.done, this.due);

  static const empty = DayScore(0, 0);

  final int done;
  final int due;

  /// 0 to 1, or null when nothing was due.
  double? get ratio => due == 0 ? null : done / due;

  bool get perfect => due > 0 && done >= due;

  @override
  bool operator ==(Object other) => other is DayScore && other.done == done && other.due == due;

  @override
  int get hashCode => Object.hash(done, due);

  @override
  String toString() => 'DayScore($done/$due)';
}

/// The score of [day] across [logs]. A habit is due when its schedule says
/// so and the day wasn't skipped. A weekly habit has no due days, so it only
/// counts on days it was done, as a bonus.
DayScore scoreOn(Iterable<HabitLog> logs, Day day, Day today) {
  if (day > today) return DayScore.empty;
  var done = 0;
  var due = 0;
  for (final log in logs) {
    if (day < log.habit.startDay || log.isSkipped(day)) continue;
    final isDone = log.isDone(day);
    if (log.habit.schedule.isDueOn(day) || isDone) {
      // Today's open habits don't count against the score until the day ends.
      if (day == today && !isDone) continue;
      due++;
      if (isDone) done++;
    }
  }
  return DayScore(done, due);
}

/// Scores for every day in [first]..[last].
Map<Day, DayScore> scoresBetween(Iterable<HabitLog> logs, Day first, Day last, Day today) => {
  for (final day in first.through(last)) day: scoreOn(logs, day, today),
};

/// A summary of the days in a range.
final class RangeSummary {
  const new({
    required this.rate,
    required this.checkIns,
    required this.perfectDays,
    required this.weekdayRates,
  });

  /// Share of due habits done, or null when nothing was due.
  final double? rate;

  /// Habit-days done.
  final int checkIns;

  /// Days where every due habit was done.
  final int perfectDays;

  /// Completion by ISO weekday: index 0 is Monday, 6 is Sunday. Null where
  /// nothing was due.
  final List<double?> weekdayRates;

  /// The weekday with the best rate, as an ISO weekday, or null.
  int? get bestWeekday {
    int? best;
    for (var i = 0; i < 7; i++) {
      final rate = weekdayRates[i];
      if (rate != null && (best == null || rate > weekdayRates[best - 1]!)) best = i + 1;
    }
    return best;
  }
}

RangeSummary summarize(Map<Day, DayScore> scores) {
  var done = 0;
  var due = 0;
  var perfect = 0;
  final weekdayDone = List.filled(7, 0);
  final weekdayDue = List.filled(7, 0);
  scores.forEach((day, score) {
    done += score.done;
    due += score.due;
    if (score.perfect) perfect++;
    weekdayDone[day.weekday - 1] += score.done;
    weekdayDue[day.weekday - 1] += score.due;
  });
  return RangeSummary(
    rate: due == 0 ? null : done / due,
    checkIns: done,
    perfectDays: perfect,
    weekdayRates: [
      for (var i = 0; i < 7; i++)
        if (weekdayDue[i] == 0) null else weekdayDone[i] / weekdayDue[i],
    ],
  );
}

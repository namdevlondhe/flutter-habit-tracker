import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/habit_log.dart';
import 'package:habits/domain/interval_timer.dart';
import 'package:habits/domain/workout.dart';
import 'package:habits/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension HabitTexts on AppLocalizations {
  /// "3 / 8 glasses", "15 / 20 min", or nothing for done/not-done habits.
  String? amountText(Habit habit, int amount) => switch (habit.kind) {
    HabitKind.check => null,
    HabitKind.count => countProgress(amount, habit.target, habit.unit ?? defaultUnit),
    HabitKind.minutes => minutesProgress(amount, habit.target),
  };

  String streakText(Streak streak) => switch (streak.unit) {
    StreakUnit.days => streakDays(streak.current),
    StreakUnit.weeks => streakWeeks(streak.current),
  };

  String bestStreakText(Streak streak) => switch (streak.unit) {
    StreakUnit.days => streakDays(streak.best),
    StreakUnit.weeks => streakWeeks(streak.best),
  };

  /// "Every day", "Mon, Wed, Fri" or "3 times a week".
  String scheduleText(Schedule schedule, {int firstWeekday = DateTime.monday}) =>
      switch (schedule) {
        Daily() => scheduleDaily,
        TimesPerWeek(:final times) => scheduleTimesPerWeek(times),
        OnWeekdays(:final weekdays) => [
          for (final weekday in orderedWeekdays(firstWeekday))
            if (weekdays.contains(weekday)) weekdayShort(weekday),
        ].join(', '),
      };

  /// "Mon".."Sun" in this language.
  String weekdayShort(int weekday) => DateFormat.E(localeName).format(_aWeek[weekday - 1]);

  /// One letter, or the shortest form the language has.
  String weekdayNarrow(int weekday) => DateFormat.EEEEE(localeName).format(_aWeek[weekday - 1]);

  String workoutName(WorkoutType type) => switch (type) {
    WorkoutType.run => workoutRun,
    WorkoutType.walk => workoutWalk,
    WorkoutType.cycle => workoutCycle,
    WorkoutType.strength => workoutStrength,
    WorkoutType.yoga => workoutYoga,
    WorkoutType.hiit => workoutHiit,
    WorkoutType.swim => workoutSwim,
    WorkoutType.other => workoutOther,
  };

  String phaseName(TimerPhase phase) => switch (phase) {
    TimerPhase.warmup => phaseWarmup,
    TimerPhase.work => phaseWork,
    TimerPhase.rest => phaseRest,
    TimerPhase.cooldown => phaseCooldown,
    TimerPhase.done => phaseDone,
  };

  /// "Sun, 13 Dec".
  String dayText(Day day) => DateFormat.MMMEd(localeName).format(day.toDateTime());

  String monthText(Day day) => DateFormat.yMMMM(localeName).format(day.toDateTime());
}

/// The weekdays in display order for weeks that start on [firstWeekday].
List<int> orderedWeekdays(int firstWeekday) => [
  for (var i = 0; i < 7; i++) (firstWeekday - 1 + i) % 7 + 1,
];

/// Monday 5 January 2026 to Sunday 11 January 2026, for weekday names.
final List<DateTime> _aWeek = [for (var d = 5; d <= 11; d++) DateTime(2026, 1, d)];

/// "4:05" or "1:02:03".
String clockText(Duration duration) {
  final total = duration.inSeconds;
  final hours = total ~/ 3600;
  final minutes = (total ~/ 60) % 60;
  final seconds = (total % 60).toString().padLeft(2, '0');
  return hours > 0 ? '$hours:${minutes.toString().padLeft(2, '0')}:$seconds' : '$minutes:$seconds';
}

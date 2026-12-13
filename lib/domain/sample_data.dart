import 'dart:math';

import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/workout.dart';

/// Habits with about ten weeks of made-up history, for the demo and for
/// screenshots. The same day and seed always give the same data.
final class SampleData {
  const new({required this.habits, required this.checkIns, required this.workouts});

  factory generate(Day today, {int seed = 7}) => _Generator(today, Random(seed)).run();

  final List<Habit> habits;
  final List<CheckIn> checkIns;
  final List<Workout> workouts;
}

final class _Generator {
  new(this.today, this.random);

  final Day today;
  final Random random;
  final checkIns = <CheckIn>[];
  final workouts = <Workout>[];

  /// A long weekend away, five weeks back: daily habits are skipped.
  late final Set<Day> holiday = {for (var i = 0; i < 3; i++) today.minusDays(37 + i)};

  SampleData run() {
    final habits = [
      Habit(
        id: 1,
        name: 'Drink water',
        emoji: '💧',
        color: 0xFF1E88E5,
        kind: HabitKind.count,
        target: 8,
        unit: 'glasses',
        schedule: const Daily(),
        reminder: const ClockTime(9, 0),
        startDay: today.minusDays(83),
      ),
      Habit(
        id: 2,
        name: 'Meditate',
        emoji: '🧘',
        color: 0xFF8E24AA,
        schedule: const Daily(),
        reminder: const ClockTime(7, 0),
        startDay: today.minusDays(76),
        sortOrder: 1,
      ),
      Habit(
        id: 3,
        name: 'Read',
        emoji: '📚',
        color: 0xFFF4511E,
        kind: HabitKind.minutes,
        target: 20,
        schedule: const Daily(),
        reminder: const ClockTime(21, 30),
        startDay: today.minusDays(69),
        sortOrder: 2,
      ),
      Habit(
        id: 4,
        name: 'Move',
        emoji: '🏃',
        color: 0xFF43A047,
        kind: HabitKind.minutes,
        target: 30,
        schedule: TimesPerWeek(4),
        startDay: today.minusDays(83),
        linkWorkouts: true,
        sortOrder: 3,
      ),
      Habit(
        id: 5,
        name: 'Journal',
        emoji: '✍️',
        color: 0xFF6D4C41,
        schedule: OnWeekdays(const [DateTime.monday, DateTime.wednesday, DateTime.friday]),
        startDay: today.minusDays(48),
        sortOrder: 4,
      ),
      Habit(
        id: 6,
        name: 'In bed by 11',
        emoji: '🛌',
        color: 0xFF3949AB,
        schedule: OnWeekdays(const [
          DateTime.sunday,
          DateTime.monday,
          DateTime.tuesday,
          DateTime.wednesday,
          DateTime.thursday,
        ]),
        startDay: today.minusDays(62),
        sortOrder: 5,
      ),
    ];

    _history(
      habits[0],
      keep: 0.9,
      recover: 0.6,
      amount: () => 8,
      partial: () => 3 + random.nextInt(5),
    );
    _history(habits[1], keep: 0.88, recover: 0.5);
    _history(
      habits[2],
      keep: 0.85,
      recover: 0.55,
      amount: () => 20 + random.nextInt(25),
      partial: () => 5 + random.nextInt(10),
    );
    _history(habits[4], keep: 0.8, recover: 0.6);
    _history(habits[5], keep: 0.75, recover: 0.5);
    _workouts(habits[3].startDay);

    // Today is under way: some water, a done meditation, nothing else yet.
    checkIns
      ..removeWhere((c) => c.day == today)
      ..add(CheckIn(habitId: 1, day: today, amount: 3))
      ..add(CheckIn(habitId: 2, day: today, amount: 1));
    return SampleData(habits: habits, checkIns: checkIns, workouts: workouts);
  }

  /// Done days follow a simple Markov chain: after a done day the habit is
  /// kept with chance [keep], after a missed day it comes back with chance
  /// [recover]. That gives the runs and gaps of a real streak.
  void _history(
    Habit habit, {
    required double keep,
    required double recover,
    int Function()? amount,
    int Function()? partial,
  }) {
    var doneYesterday = true;
    for (final day in habit.startDay.through(today.minusDays(1))) {
      if (!habit.schedule.isDueOn(day)) continue;
      if (holiday.contains(day)) {
        checkIns.add(CheckIn(habitId: habit.id, day: day, skipped: true));
        continue;
      }
      final done = random.nextDouble() < (doneYesterday ? keep : recover);
      doneYesterday = done;
      if (done) {
        checkIns.add(CheckIn(habitId: habit.id, day: day, amount: amount?.call() ?? 1));
      } else if (partial != null && random.nextBool()) {
        checkIns.add(CheckIn(habitId: habit.id, day: day, amount: partial()));
      }
    }
  }

  /// Three to five workouts a week, mornings or evenings.
  void _workouts(Day start) {
    const types = [
      WorkoutType.run,
      WorkoutType.strength,
      WorkoutType.yoga,
      WorkoutType.hiit,
      WorkoutType.cycle,
    ];
    for (var week = start; week <= today.minusDays(1); week = week.plusDays(7)) {
      final days = List.generate(7, week.plusDays)..shuffle(random);
      final count = 3 + random.nextInt(3);
      for (final day in days.take(count)) {
        if (day >= today || day < start || holiday.contains(day)) continue;
        final type = types[random.nextInt(types.length)];
        final morning = random.nextBool();
        workouts.add(
          Workout(
            type: type,
            startedAt: day.toDateTime().add(
              Duration(hours: morning ? 7 : 18, minutes: morning ? 0 : 30),
            ),
            duration: Duration(minutes: 20 + random.nextInt(6) * 5, seconds: random.nextInt(60)),
            rounds: type == WorkoutType.hiit ? 8 : null,
          ),
        );
      }
    }
    workouts.sort((a, b) => a.startedAt.compareTo(b.startedAt));
  }
}

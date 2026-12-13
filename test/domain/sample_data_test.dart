import 'package:flutter_test/flutter_test.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit_log.dart';
import 'package:habits/domain/sample_data.dart';

void main() {
  final today = Day(2026, 12, 9);

  test('is the same for the same day', () {
    final a = SampleData.generate(today);
    final b = SampleData.generate(today);
    expect(a.checkIns, b.checkIns);
    expect(a.workouts, b.workouts);
    expect(a.habits, b.habits);
  });

  test('stays inside each habit’s days, one check-in per habit and day', () {
    final data = SampleData.generate(today);
    final byId = {for (final habit in data.habits) habit.id: habit};
    expect(byId, hasLength(data.habits.length));
    final keys = <(int, Day)>{};
    for (final checkIn in data.checkIns) {
      final habit = byId[checkIn.habitId]!;
      expect(checkIn.day >= habit.startDay && checkIn.day <= today, isTrue, reason: '$checkIn');
      expect(keys.add((checkIn.habitId, checkIn.day)), isTrue, reason: 'duplicate $checkIn');
    }
    expect(data.workouts.every((w) => w.day < today), isTrue);
  });

  test('looks lived in: real streaks, a holiday and a day in progress', () {
    final data = SampleData.generate(today);
    final logs = [
      for (final habit in data.habits) HabitLog(habit, data.checkIns, workouts: data.workouts),
    ];
    expect(logs.map((l) => l.streak(today).best).reduce((a, b) => a > b ? a : b), greaterThan(7));
    expect(data.checkIns.where((c) => c.skipped), isNotEmpty);
    expect(logs.where((l) => l.isDone(today)), hasLength(1));
    expect(logs.first.amountOn(today), 3);
    expect(data.workouts.length, greaterThan(30));
  });
}

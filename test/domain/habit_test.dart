import 'package:flutter_test/flutter_test.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';

void main() {
  test('schedules round-trip through their text form', () {
    final schedules = [
      const Daily(),
      OnWeekdays(const [5, 1, 3]),
      TimesPerWeek(3),
    ];
    for (final schedule in schedules) {
      expect(Schedule.decode(schedule.encode()), schedule);
    }
    expect(OnWeekdays(const [5, 1, 3]).encode(), 'days:1,3,5');
    expect(() => Schedule.decode('monthly:2'), throwsFormatException);
  });

  test('schedules reject impossible days', () {
    expect(() => OnWeekdays(const <int>[]), throwsArgumentError);
    expect(() => OnWeekdays(const [0, 1]), throwsArgumentError);
    expect(() => TimesPerWeek(7), throwsArgumentError);
  });

  test('only fixed days are due on a particular day', () {
    final monday = Day(2026, 12, 7);
    expect(const Daily().isDueOn(monday), isTrue);
    expect(OnWeekdays(const [DateTime.monday]).isDueOn(monday), isTrue);
    expect(OnWeekdays(const [DateTime.monday]).isDueOn(monday.plusDays(1)), isFalse);
    expect(TimesPerWeek(3).isDueOn(monday), isFalse);
  });

  test('copyWith can clear optional fields', () {
    final habit = Habit(
      name: 'Read',
      emoji: '📚',
      color: 0xFFF4511E,
      schedule: const Daily(),
      startDay: Day(2026, 12, 1),
      reminder: const ClockTime(21, 30),
      unit: 'pages',
    );
    final cleared = habit.copyWith(reminder: () => null, unit: () => null);
    expect(cleared.reminder, isNull);
    expect(cleared.unit, isNull);
    expect(habit.copyWith(name: 'Read more').reminder, const ClockTime(21, 30));
    expect(habit.copyWith(), habit);
  });

  test('clock times sort and print as HH:MM', () {
    expect(const ClockTime.fromMinutes(21 * 60 + 5).toString(), '21:05');
    expect(const ClockTime(7, 0).compareTo(const ClockTime(6, 59)), greaterThan(0));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:habits/domain/day.dart';

void main() {
  test('counts days from 1 January 1970, a Thursday', () {
    expect(Day(1970, 1, 1).epochDay, 0);
    expect(Day(1970, 1, 1).weekday, DateTime.thursday);
    expect(Day(2026, 12, 13).epochDay, 20800);
    expect(Day(2026, 12, 13).weekday, DateTime.sunday);
    expect(Day(1969, 12, 31).epochDay, -1);
    expect(Day(1969, 12, 31).weekday, DateTime.wednesday);
  });

  test('round-trips calendar fields, leap days included', () {
    for (final day in Day(2023, 12, 25).through(Day(2025, 1, 5))) {
      expect(Day(day.year, day.month, day.day), day);
      expect(Day.parse(day.toString()), day);
    }
    expect(Day(2024, 2, 28).plusDays(1), Day(2024, 2, 29));
    expect(Day(2025, 2, 28).plusDays(1), Day(2025, 3, 1));
    expect(Day(2024, 2, 1).daysInMonth, 29);
    expect(Day(2026, 4, 30).daysInMonth, 30);
  });

  test('a daylight saving change does not move the day', () {
    // Europe moved its clocks forward on 29 March 2026: local midnight to
    // midnight was 23 hours. Counting days in UTC is not affected by that.
    final before = Day.of(DateTime(2026, 3, 28, 23, 30));
    final after = Day.of(DateTime(2026, 3, 30, 0, 30));
    expect(before.daysUntil(after), 2);
    expect(Day(2026, 3, 29).toDateTime(), DateTime(2026, 3, 29));
  });

  test('finds the start of the week for any first weekday', () {
    final sunday = Day(2026, 12, 13);
    expect(sunday.startOfWeek(DateTime.monday), Day(2026, 12, 7));
    expect(sunday.startOfWeek(DateTime.sunday), sunday);
    expect(Day(2026, 12, 7).startOfWeek(DateTime.monday), Day(2026, 12, 7));
    expect(Day(2026, 12, 12).startOfWeek(DateTime.saturday), Day(2026, 12, 12));
  });

  test('compares, lists ranges and rejects bad text', () {
    final a = Day(2026, 1, 1);
    final b = a.plusDays(3);
    expect(a < b && b > a && a <= a && b >= b, isTrue);
    expect(a.through(b).length, 4);
    expect(b.through(a), isEmpty);
    expect(a.toString(), '2026-01-01');
    expect(() => Day.parse('2026-1-1'), throwsFormatException);
  });
}

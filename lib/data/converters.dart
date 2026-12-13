import 'package:drift/drift.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';

/// Stores a [Day] as its day number, so range queries are plain integer
/// comparisons.
final class DayConverter extends TypeConverter<Day, int> {
  const new();

  @override
  Day fromSql(int fromDb) => Day.fromEpochDay(fromDb);

  @override
  int toSql(Day value) => value.epochDay;
}

/// Stores a [Schedule] as its short text form, such as `days:1,3,5`.
final class ScheduleConverter extends TypeConverter<Schedule, String> {
  const new();

  @override
  Schedule fromSql(String fromDb) => Schedule.decode(fromDb);

  @override
  String toSql(Schedule value) => value.encode();
}

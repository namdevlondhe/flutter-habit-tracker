import 'package:meta/meta.dart';

/// A calendar day with no time of day and no time zone.
///
/// Streaks are counted in calendar days. Doing that arithmetic on local
/// [DateTime] values breaks twice a year, when a daylight saving change makes
/// one day 23 or 25 hours long, so the app stores and compares days as a plain
/// count of days since 1 January 1970.
@immutable
final class Day implements Comparable<Day> {
  /// The day with the given calendar [year], [month] (1–12) and [day] (1–31).
  factory(int year, int month, int day) => Day.fromEpochDay(
    DateTime.utc(year, month, day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay,
  );

  /// The day [epochDay] days after 1 January 1970.
  const new fromEpochDay(this.epochDay);

  /// The local calendar day of [time].
  factory of(DateTime time) => Day(time.year, time.month, time.day);

  /// Parses an ISO 8601 date such as `2026-12-12`.
  factory parse(String iso) {
    final match = _iso.firstMatch(iso);
    if (match == null) throw FormatException('Not a date', iso);
    return Day(int.parse(match[1]!), int.parse(match[2]!), int.parse(match[3]!));
  }

  static final _iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// Days since 1 January 1970, which is day 0.
  final int epochDay;

  DateTime get _utc =>
      DateTime.fromMillisecondsSinceEpoch(epochDay * Duration.millisecondsPerDay, isUtc: true);

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  /// ISO weekday: [DateTime.monday] (1) to [DateTime.sunday] (7).
  int get weekday => (epochDay + 3) % 7 + 1;

  /// The number of days in this day's month.
  int get daysInMonth => DateTime.utc(year, month + 1, 0).day;

  Day get firstOfMonth => Day(year, month, 1);

  Day plusDays(int days) => Day.fromEpochDay(epochDay + days);

  Day minusDays(int days) => Day.fromEpochDay(epochDay - days);

  /// Days from this day to [other]; negative when [other] is earlier.
  int daysUntil(Day other) => other.epochDay - epochDay;

  /// The first day of the week that holds this day, for weeks that start on
  /// [firstWeekday].
  Day startOfWeek(int firstWeekday) => minusDays((weekday - firstWeekday) % 7);

  /// Local midnight at the start of this day.
  DateTime toDateTime() => DateTime(year, month, day);

  /// The days from this day up to and including [last].
  Iterable<Day> through(Day last) sync* {
    for (var epoch = epochDay; epoch <= last.epochDay; epoch++) {
      yield Day.fromEpochDay(epoch);
    }
  }

  bool operator <(Day other) => epochDay < other.epochDay;
  bool operator <=(Day other) => epochDay <= other.epochDay;
  bool operator >(Day other) => epochDay > other.epochDay;
  bool operator >=(Day other) => epochDay >= other.epochDay;

  @override
  int compareTo(Day other) => epochDay.compareTo(other.epochDay);

  @override
  bool operator ==(Object other) => other is Day && other.epochDay == epochDay;

  @override
  int get hashCode => epochDay.hashCode;

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}

import 'package:collection/collection.dart';
import 'package:habits/domain/day.dart';
import 'package:meta/meta.dart';

/// How a habit is measured each day.
enum HabitKind {
  /// Done or not done.
  check,

  /// A number of times a day, such as 8 glasses of water.
  count,

  /// Minutes a day, such as 20 minutes of reading. Workouts can add to it.
  minutes,
}

/// The days a habit is meant to be done.
@immutable
sealed class Schedule {
  const new();

  /// Reads the text written by [encode].
  factory decode(String text) {
    final parts = text.split(':');
    return switch (parts) {
      ['daily'] => const Daily(),
      ['days', final days] => OnWeekdays(days.split(',').map(int.parse)),
      ['weekly', final times] => TimesPerWeek(int.parse(times)),
      _ => throw FormatException('Unknown schedule', text),
    };
  }

  /// A short text form for storage, such as `days:1,3,5`.
  String encode();

  /// Whether the habit is due on [day] itself. A weekly target is never due on
  /// one particular day: any day of the week counts towards it.
  bool isDueOn(Day day);
}

/// Every day.
final class Daily extends Schedule {
  const new();

  @override
  String encode() => 'daily';

  @override
  bool isDueOn(Day day) => true;

  @override
  bool operator ==(Object other) => other is Daily;

  @override
  int get hashCode => 1;
}

/// Fixed days of the week, such as Monday, Wednesday and Friday.
final class OnWeekdays extends Schedule {
  /// [weekdays] are ISO weekdays, [DateTime.monday] (1) to [DateTime.sunday] (7).
  new(Iterable<int> weekdays) : weekdays = Set.unmodifiable(weekdays) {
    if (this.weekdays.isEmpty || this.weekdays.any((d) => d < 1 || d > 7)) {
      throw ArgumentError.value(weekdays, 'weekdays', 'Pick one or more days from 1 to 7');
    }
  }

  final Set<int> weekdays;

  @override
  String encode() => 'days:${(weekdays.toList()..sort()).join(',')}';

  @override
  bool isDueOn(Day day) => weekdays.contains(day.weekday);

  @override
  bool operator ==(Object other) =>
      other is OnWeekdays && const SetEquality<int>().equals(other.weekdays, weekdays);

  @override
  int get hashCode => const SetEquality<int>().hash(weekdays);
}

/// A number of days a week, on any days.
final class TimesPerWeek extends Schedule {
  new(this.times) {
    if (times < 1 || times > 6) {
      throw ArgumentError.value(times, 'times', 'Use 1 to 6; every day is a daily habit');
    }
  }

  final int times;

  @override
  String encode() => 'weekly:$times';

  @override
  bool isDueOn(Day day) => false;

  @override
  bool operator ==(Object other) => other is TimesPerWeek && other.times == times;

  @override
  int get hashCode => times.hashCode;
}

/// A time of day for a reminder.
@immutable
final class ClockTime implements Comparable<ClockTime> {
  const new(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24, 'hour'),
      assert(minute >= 0 && minute < 60, 'minute');

  /// The time [minutes] minutes after midnight.
  const new fromMinutes(int minutes) : this(minutes ~/ 60, minutes % 60);

  final int hour;
  final int minute;

  int get inMinutes => hour * 60 + minute;

  @override
  int compareTo(ClockTime other) => inMinutes.compareTo(other.inMinutes);

  @override
  bool operator ==(Object other) => other is ClockTime && other.inMinutes == inMinutes;

  @override
  int get hashCode => inMinutes.hashCode;

  @override
  String toString() => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

/// Something to do regularly, such as "Drink 8 glasses of water every day".
@immutable
final class Habit {
  const new({
    required this.name,
    required this.emoji,
    required this.color,
    required this.schedule,
    required this.startDay,
    this.id = 0,
    this.kind = HabitKind.check,
    this.target = 1,
    this.unit,
    this.reminder,
    this.linkWorkouts = false,
    this.archived = false,
    this.sortOrder = 0,
  });

  /// The database id; 0 for a habit that is not saved yet.
  final int id;
  final String name;
  final String emoji;

  /// An ARGB colour, such as `0xFF4CAF50`.
  final int color;
  final HabitKind kind;

  /// The daily amount that counts as done: 1 for [HabitKind.check], the count
  /// for [HabitKind.count] and the minutes for [HabitKind.minutes].
  final int target;

  /// What [HabitKind.count] counts, such as "glasses".
  final String? unit;
  final Schedule schedule;
  final ClockTime? reminder;

  /// The first day the habit is tracked. Earlier days never break a streak.
  final Day startDay;

  /// For [HabitKind.minutes]: logged workouts add their minutes.
  final bool linkWorkouts;
  final bool archived;
  final int sortOrder;

  bool get isWeekly => schedule is TimesPerWeek;

  bool isDone(int amount) => amount >= target;

  Habit copyWith({
    int? id,
    String? name,
    String? emoji,
    int? color,
    HabitKind? kind,
    int? target,
    String? Function()? unit,
    Schedule? schedule,
    ClockTime? Function()? reminder,
    Day? startDay,
    bool? linkWorkouts,
    bool? archived,
    int? sortOrder,
  }) => Habit(
    id: id ?? this.id,
    name: name ?? this.name,
    emoji: emoji ?? this.emoji,
    color: color ?? this.color,
    kind: kind ?? this.kind,
    target: target ?? this.target,
    unit: unit != null ? unit() : this.unit,
    schedule: schedule ?? this.schedule,
    reminder: reminder != null ? reminder() : this.reminder,
    startDay: startDay ?? this.startDay,
    linkWorkouts: linkWorkouts ?? this.linkWorkouts,
    archived: archived ?? this.archived,
    sortOrder: sortOrder ?? this.sortOrder,
  );

  @override
  bool operator ==(Object other) =>
      other is Habit &&
      other.id == id &&
      other.name == name &&
      other.emoji == emoji &&
      other.color == color &&
      other.kind == kind &&
      other.target == target &&
      other.unit == unit &&
      other.schedule == schedule &&
      other.reminder == reminder &&
      other.startDay == startDay &&
      other.linkWorkouts == linkWorkouts &&
      other.archived == archived &&
      other.sortOrder == sortOrder;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    emoji,
    color,
    kind,
    target,
    unit,
    schedule,
    reminder,
    startDay,
    linkWorkouts,
    archived,
    sortOrder,
  );

  @override
  String toString() => 'Habit($id, $name)';
}

/// One habit's record for one day.
@immutable
final class CheckIn {
  const new({required this.habitId, required this.day, this.amount = 0, this.skipped = false});

  final int habitId;
  final Day day;

  /// 1 for a done [HabitKind.check] habit; otherwise the count or minutes.
  final int amount;

  /// A rest day, sick day or holiday: it neither counts nor breaks a streak.
  final bool skipped;

  @override
  bool operator ==(Object other) =>
      other is CheckIn &&
      other.habitId == habitId &&
      other.day == day &&
      other.amount == amount &&
      other.skipped == skipped;

  @override
  int get hashCode => Object.hash(habitId, day, amount, skipped);

  @override
  String toString() => 'CheckIn($habitId, $day, $amount${skipped ? ', skipped' : ''})';
}

import 'package:habits/domain/day.dart';
import 'package:meta/meta.dart';

/// Kinds of workout, with a typical MET value (energy use compared with
/// sitting still). The values are rounded from the Compendium of Physical
/// Activities and are only good for a rough calorie estimate.
enum WorkoutType {
  run('🏃', 9.8),
  walk('🚶', 3.5),
  cycle('🚴', 7.5),
  strength('🏋️', 5),
  yoga('🧘', 2.5),
  hiit('⚡', 8),
  swim('🏊', 6),
  other('💪', 4);

  new(this.emoji, this.met);

  final String emoji;
  final double met;
}

/// A finished workout.
@immutable
final class Workout {
  const new({
    required this.type,
    required this.startedAt,
    required this.duration,
    this.id = 0,
    this.rounds,
    this.note = '',
  });

  /// The database id; 0 for a workout that is not saved yet.
  final int id;
  final WorkoutType type;

  /// Local start time.
  final DateTime startedAt;
  final Duration duration;

  /// Rounds finished, for interval workouts.
  final int? rounds;
  final String note;

  Day get day => Day.of(startedAt);

  /// Whole minutes, rounded to the nearest minute.
  int get minutes => (duration.inSeconds + 30) ~/ 60;

  /// Rough energy use in kilocalories for someone weighing [weightKg].
  double calories(double weightKg) => type.met * weightKg * duration.inSeconds / 3600;

  @override
  bool operator ==(Object other) =>
      other is Workout &&
      other.id == id &&
      other.type == type &&
      other.startedAt == startedAt &&
      other.duration == duration &&
      other.rounds == rounds &&
      other.note == note;

  @override
  int get hashCode => Object.hash(id, type, startedAt, duration, rounds, note);

  @override
  String toString() => 'Workout($id, ${type.name}, $startedAt, ${duration.inMinutes} min)';
}

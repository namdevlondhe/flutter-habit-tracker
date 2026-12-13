import 'package:habits/domain/workout.dart';
import 'package:meta/meta.dart';

enum TimerPhase { warmup, work, rest, cooldown, done }

/// One stretch of an interval workout.
final class TimerSegment {
  const new(this.phase, this.round, this.start, this.length);

  final TimerPhase phase;

  /// 1-based; 0 for warm-up and cool-down.
  final int round;
  final Duration start;
  final Duration length;

  Duration get end => start + length;

  @override
  String toString() => 'TimerSegment(${phase.name} $round, $start + $length)';
}

/// An interval workout: optional warm-up, rounds of work and rest, and an
/// optional cool-down. There is no rest after the last round.
final class IntervalPlan {
  new({
    required this.name,
    required this.work,
    required this.rounds,
    this.rest = Duration.zero,
    this.warmup = Duration.zero,
    this.cooldown = Duration.zero,
    this.type = WorkoutType.hiit,
  }) : assert(rounds > 0, 'rounds'),
       assert(work > Duration.zero, 'work') {
    var start = Duration.zero;
    void add(TimerPhase phase, int round, Duration length) {
      if (length <= Duration.zero) return;
      segments.add(TimerSegment(phase, round, start, length));
      start += length;
    }

    add(TimerPhase.warmup, 0, warmup);
    for (var round = 1; round <= rounds; round++) {
      add(TimerPhase.work, round, work);
      if (round < rounds) add(TimerPhase.rest, round, rest);
    }
    add(TimerPhase.cooldown, 0, cooldown);
    total = start;
  }

  /// 20 s on, 10 s off, 8 rounds.
  static final tabata = IntervalPlan(
    name: 'Tabata',
    work: const Duration(seconds: 20),
    rest: const Duration(seconds: 10),
    rounds: 8,
    warmup: const Duration(seconds: 10),
  );

  /// 30 s on, 30 s off, 10 rounds.
  static final thirtyThirty = IntervalPlan(
    name: '30/30',
    work: const Duration(seconds: 30),
    rest: const Duration(seconds: 30),
    rounds: 10,
    warmup: const Duration(minutes: 1),
    cooldown: const Duration(minutes: 1),
  );

  /// A new minute every minute, for 10 minutes.
  static final emom = IntervalPlan(
    name: 'EMOM 10',
    work: const Duration(minutes: 1),
    rounds: 10,
    type: WorkoutType.strength,
  );

  static final List<IntervalPlan> presets = [tabata, thirtyThirty, emom];

  final String name;
  final Duration work;
  final Duration rest;
  final int rounds;
  final Duration warmup;
  final Duration cooldown;
  final WorkoutType type;
  final segments = <TimerSegment>[];
  late final Duration total;

  /// The segment running at [elapsed], or null once the plan is over.
  TimerSegment? segmentAt(Duration elapsed) {
    for (final segment in segments) {
      if (elapsed < segment.end) return segment;
    }
    return null;
  }

  IntervalPlan copyWith({String? name, Duration? work, Duration? rest, int? rounds}) =>
      IntervalPlan(
        name: name ?? this.name,
        work: work ?? this.work,
        rest: rest ?? this.rest,
        rounds: rounds ?? this.rounds,
        warmup: warmup,
        cooldown: cooldown,
        type: type,
      );
}

/// The timer at one moment.
final class TimerSnapshot {
  const new({
    required this.phase,
    required this.round,
    required this.rounds,
    required this.elapsed,
    required this.total,
    required this.phaseElapsed,
    required this.phaseLength,
    required this.running,
  });

  final TimerPhase phase;
  final int round;
  final int rounds;
  final Duration elapsed;
  final Duration total;
  final Duration phaseElapsed;
  final Duration phaseLength;
  final bool running;

  Duration get phaseRemaining => phaseLength - phaseElapsed;

  /// 0 to 1 through the current phase.
  double get phaseProgress =>
      phaseLength == Duration.zero ? 1 : phaseElapsed.inMicroseconds / phaseLength.inMicroseconds;

  /// 0 to 1 through the whole workout.
  double get totalProgress =>
      total == Duration.zero ? 1 : elapsed.inMicroseconds / total.inMicroseconds;

  bool get finished => phase == TimerPhase.done;
}

/// Something the user should hear or feel.
@immutable
sealed class TimerCue {
  const new();
}

/// A new phase began.
final class PhaseStarted extends TimerCue {
  const new(this.phase, this.round);

  final TimerPhase phase;
  final int round;

  @override
  bool operator ==(Object other) =>
      other is PhaseStarted && other.phase == phase && other.round == round;

  @override
  int get hashCode => Object.hash(phase, round);

  @override
  String toString() => 'PhaseStarted(${phase.name}, $round)';
}

/// [secondsLeft] (3, 2 or 1) seconds remain in a work or rest phase.
final class Countdown extends TimerCue {
  const new(this.secondsLeft);

  final int secondsLeft;

  @override
  bool operator ==(Object other) => other is Countdown && other.secondsLeft == secondsLeft;

  @override
  int get hashCode => secondsLeft.hashCode;

  @override
  String toString() => 'Countdown($secondsLeft)';
}

/// One run of an [IntervalPlan].
///
/// Times are readings of a monotonic clock, such as a running [Stopwatch]'s
/// elapsed time. The session keeps no clock of its own, so it can be tested
/// step by step, and it keeps counting while the app is in the background.
final class IntervalSession {
  new(this.plan);

  static const _countdownSeconds = 3;

  final IntervalPlan plan;
  Duration _banked = Duration.zero;
  Duration? _resumedAt;

  bool get running => _resumedAt != null;

  bool get started => running || _banked > Duration.zero;

  Duration elapsed(Duration now) {
    final resumedAt = _resumedAt;
    final total = resumedAt == null ? _banked : _banked + (now - resumedAt);
    return total > plan.total ? plan.total : total;
  }

  void start(Duration now) {
    if (running || elapsed(now) >= plan.total) return;
    _resumedAt = now;
  }

  void pause(Duration now) {
    if (!running) return;
    _banked = elapsed(now);
    _resumedAt = null;
  }

  /// Jumps to the start of the next segment.
  void skip(Duration now) {
    final segment = plan.segmentAt(elapsed(now));
    if (segment == null) return;
    _banked = segment.end;
    if (running) _resumedAt = now;
  }

  TimerSnapshot snapshot(Duration now) {
    final elapsed = this.elapsed(now);
    final segment = plan.segmentAt(elapsed);
    if (segment == null) {
      return TimerSnapshot(
        phase: TimerPhase.done,
        round: plan.rounds,
        rounds: plan.rounds,
        elapsed: plan.total,
        total: plan.total,
        phaseElapsed: Duration.zero,
        phaseLength: Duration.zero,
        running: false,
      );
    }
    return TimerSnapshot(
      phase: segment.phase,
      round: segment.round,
      rounds: plan.rounds,
      elapsed: elapsed,
      total: plan.total,
      phaseElapsed: elapsed - segment.start,
      phaseLength: segment.length,
      running: running,
    );
  }

  /// The cues for the time from [before] (exclusive) to [after] (inclusive),
  /// both elapsed times. Pass a negative [before] to include the first
  /// segment's start.
  List<TimerCue> cuesBetween(Duration before, Duration after) {
    bool within(Duration t) => t > before && t <= after;
    final cues = <TimerCue>[];
    for (final segment in plan.segments) {
      if (segment.end <= before) continue;
      if (segment.start > after) break;
      if (within(segment.start)) cues.add(PhaseStarted(segment.phase, segment.round));
      final counts = segment.phase == TimerPhase.work || segment.phase == TimerPhase.rest;
      if (!counts || segment.length.inSeconds <= _countdownSeconds) continue;
      for (var s = _countdownSeconds; s >= 1; s--) {
        if (within(segment.end - Duration(seconds: s))) cues.add(Countdown(s));
      }
    }
    if (within(plan.total)) cues.add(const PhaseStarted(TimerPhase.done, 0));
    return cues;
  }
}

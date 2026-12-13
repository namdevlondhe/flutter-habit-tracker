import 'package:flutter_test/flutter_test.dart';
import 'package:habits/domain/interval_timer.dart';

Duration s(num seconds) => Duration(milliseconds: (seconds * 1000).round());

void main() {
  test('a plan has no rest after the last round', () {
    final plan = IntervalPlan.tabata;
    expect(plan.segments, hasLength(1 + 8 + 7));
    expect(plan.segments.first.phase, TimerPhase.warmup);
    expect(plan.segments.last.phase, TimerPhase.work);
    expect(plan.segments.last.round, 8);
    expect(plan.total, s(10 + 8 * 20 + 7 * 10));
  });

  test('zero-length phases are left out', () {
    final emom = IntervalPlan.emom;
    expect(emom.segments.map((x) => x.phase).toSet(), {TimerPhase.work});
    expect(emom.total, const Duration(minutes: 10));
  });

  test('snapshots follow the clock while running', () {
    final session = IntervalSession(IntervalPlan.tabata)..start(s(100));
    var now = s(100 + 15);
    var snap = session.snapshot(now);
    expect(snap.phase, TimerPhase.work);
    expect(snap.round, 1);
    expect(snap.phaseRemaining, s(15));
    expect(snap.phaseProgress, closeTo(0.25, 1e-9));

    now = s(100 + 10 + 20 + 5);
    snap = session.snapshot(now);
    expect((snap.phase, snap.round, snap.phaseRemaining), (TimerPhase.rest, 1, s(5)));

    snap = session.snapshot(s(100 + 1000));
    expect(snap.finished, isTrue);
    expect(snap.totalProgress, 1);
  });

  test('pause holds the time and resume carries on', () {
    final session = IntervalSession(IntervalPlan.tabata)
      ..start(s(0))
      ..pause(s(12));
    expect(session.running, isFalse);
    expect(session.elapsed(s(500)), s(12));
    session.start(s(600));
    expect(session.elapsed(s(603)), s(15));
    expect(session.started, isTrue);
  });

  test('skip jumps to the next segment, paused or running', () {
    final session = IntervalSession(IntervalPlan.tabata)
      ..start(s(0))
      ..skip(s(3));
    expect(session.snapshot(s(3)).phase, TimerPhase.work);
    expect(session.elapsed(s(4)), s(11));
    session
      ..pause(s(4))
      ..skip(s(4));
    expect(session.snapshot(s(9)).phase, TimerPhase.rest);
    expect(session.elapsed(s(9)), s(30));
  });

  test('a finished session cannot be started again', () {
    final session = IntervalSession(IntervalPlan.tabata)..start(s(0));
    expect(session.snapshot(s(1000)).finished, isTrue);
    session
      ..pause(s(1000))
      ..start(s(1001));
    expect(session.running, isFalse);
  });

  test('cues phase starts, the last three seconds and the end', () {
    final session = IntervalSession(IntervalPlan.tabata);
    expect(session.cuesBetween(s(-1), s(0)), [const PhaseStarted(TimerPhase.warmup, 0)]);
    // The warm-up has no countdown; the first work round does.
    expect(session.cuesBetween(s(0), s(10)), [const PhaseStarted(TimerPhase.work, 1)]);
    expect(session.cuesBetween(s(26.5), s(27.5)), [const Countdown(3)]);
    expect(session.cuesBetween(s(27.5), s(30)), [
      const Countdown(2),
      const Countdown(1),
      const PhaseStarted(TimerPhase.rest, 1),
    ]);
    // A long gap, such as a phone in a pocket, yields every cue it skipped.
    final all = session.cuesBetween(s(-1), IntervalPlan.tabata.total);
    expect(all.whereType<PhaseStarted>(), hasLength(16 + 1));
    expect(all.whereType<Countdown>(), hasLength(15 * 3));
    expect(all.last, const PhaseStarted(TimerPhase.done, 0));
  });

  test('copyWith rebuilds the segments', () {
    final shorter = IntervalPlan.tabata.copyWith(rounds: 4);
    expect(shorter.segments, hasLength(1 + 4 + 3));
    expect(shorter.total, s(10 + 4 * 20 + 3 * 10));
  });
}

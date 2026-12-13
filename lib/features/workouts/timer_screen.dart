import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habits/app/providers.dart';
import 'package:habits/app/texts.dart';
import 'package:habits/domain/interval_timer.dart';
import 'package:habits/domain/workout.dart';
import 'package:habits/platform/host_bridge.dart';
import 'package:habits/widgets/progress_ring.dart';
import 'package:material_ui/material_ui.dart';

/// A monotonic clock for the timer. Tests replace it with one they advance.
final monotonicClockProvider = Provider<Duration Function()>((ref) {
  final stopwatch = Stopwatch()..start();
  return () => stopwatch.elapsed;
});

class TimerScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends ConsumerState<TimerScreen> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((_) => _tick());
  IntervalPlan _plan = IntervalPlan.presets.first;
  WorkoutType _type = IntervalPlan.presets.first.type;
  IntervalSession? _session;
  DateTime? _startedAt;
  Duration _lastElapsed = Duration.zero;
  TimerSnapshot? _snapshot;
  var _asking = false;
  HostBridge? _bridge;

  Duration _now() => ref.read(monotonicClockProvider)();

  void _start() {
    final session = IntervalSession(_plan)..start(_now());
    setState(() {
      _session = session;
      _startedAt = ref.read(clockProvider)();
      _lastElapsed = const Duration(microseconds: -1);
    });
    final bridge = ref.read(hostBridgeProvider);
    _bridge = bridge;
    unawaited(bridge.setKeepScreenOn(on: true));
    _ticker.start();
    _tick();
  }

  void _tick() {
    final session = _session;
    if (session == null) return;
    final now = _now();
    final elapsed = session.elapsed(now);
    session.cuesBetween(_lastElapsed, elapsed).forEach(_cue);
    _lastElapsed = elapsed;
    setState(() => _snapshot = session.snapshot(now));
    if (_snapshot!.finished) {
      _ticker.stop();
      unawaited(_askToSave());
    }
  }

  void _cue(TimerCue cue) {
    switch (cue) {
      case Countdown():
        unawaited(HapticFeedback.selectionClick());
      case PhaseStarted(phase: TimerPhase.work):
        unawaited(HapticFeedback.heavyImpact());
      case PhaseStarted(phase: TimerPhase.done):
        unawaited(HapticFeedback.vibrate());
      case PhaseStarted():
        unawaited(HapticFeedback.mediumImpact());
    }
  }

  void _toggle() {
    final session = _session!;
    final now = _now();
    if (session.running) {
      session.pause(now);
      _ticker.stop();
    } else {
      session.start(now);
      _ticker.start();
    }
    _tick();
  }

  void _skip() {
    _session!.skip(_now());
    _tick();
  }

  Future<void> _finish() async {
    _session!.pause(_now());
    _ticker.stop();
    _tick();
    if (!_snapshot!.finished) await _askToSave();
  }

  bool _matches(IntervalPlan preset) =>
      preset.work == _plan.work &&
      preset.rest == _plan.rest &&
      preset.rounds == _plan.rounds &&
      preset.warmup == _plan.warmup &&
      preset.cooldown == _plan.cooldown;

  /// Work rounds that ran to the end.
  int _roundsDone(Duration elapsed) =>
      _plan.segments.where((s) => s.phase == TimerPhase.work && s.end <= elapsed).length;

  Future<void> _askToSave() async {
    if (_asking) return;
    _asking = true;
    final l10n = context.l10n;
    final elapsed = _session!.elapsed(_now());
    final save = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l10n.saveWorkoutTitle),
        content: Text(l10n.saveWorkoutBody(clockText(elapsed), l10n.workoutName(_type))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.discard)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.save)),
        ],
      ),
    );
    _asking = false;
    if (!mounted) return;
    if (save ?? false) {
      await ref
          .read(storeProvider)
          .saveWorkout(
            Workout(
              type: _type,
              startedAt: _startedAt!,
              duration: elapsed,
              rounds: _roundsDone(elapsed),
            ),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.workoutSaved)));
    }
    context.pop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    unawaited(_bridge?.setKeepScreenOn(on: false));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = _session;
    return PopScope(
      canPop: session == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_finish());
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.intervalTimer)),
        body: session == null ? _setup(context) : _running(context, _snapshot!),
      ),
    );
  }

  Widget _setup(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.presetsLabel, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final preset in IntervalPlan.presets)
              ChoiceChip(
                label: Text(preset.name),
                selected: _matches(preset),
                onSelected: (_) => setState(() {
                  _plan = preset;
                  _type = preset.type;
                }),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _SecondsRow(
          label: l10n.workLabel,
          value: _plan.work,
          min: const Duration(seconds: 5),
          onChanged: (work) => setState(() => _plan = _plan.copyWith(work: work)),
        ),
        _SecondsRow(
          label: l10n.restLabel,
          value: _plan.rest,
          min: Duration.zero,
          onChanged: (rest) => setState(() => _plan = _plan.copyWith(rest: rest)),
        ),
        Row(
          children: [
            Expanded(child: Text(l10n.roundsLabel, style: theme.textTheme.titleMedium)),
            IconButton.outlined(
              tooltip: l10n.decrease,
              onPressed: _plan.rounds <= 1
                  ? null
                  : () => setState(() => _plan = _plan.copyWith(rounds: _plan.rounds - 1)),
              icon: const Icon(Icons.remove),
            ),
            SizedBox(
              width: 64,
              child: Text(
                '${_plan.rounds}',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
            ),
            IconButton.outlined(
              tooltip: l10n.increase,
              onPressed: _plan.rounds >= 50
                  ? null
                  : () => setState(() => _plan = _plan.copyWith(rounds: _plan.rounds + 1)),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.typeLabel, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final type in WorkoutType.values)
              ChoiceChip(
                avatar: Text(type.emoji),
                // The colour shows the choice; a tick would cover the emoji.
                showCheckmark: false,
                label: Text(l10n.workoutName(type)),
                selected: _type == type,
                onSelected: (_) => setState(() => _type = type),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          l10n.totalTime(clockText(_plan.total)),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _start,
          icon: const Icon(Icons.play_arrow),
          label: Text(l10n.start),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
        ),
      ],
    );
  }

  Widget _running(BuildContext context, TimerSnapshot snapshot) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = switch (snapshot.phase) {
      TimerPhase.work => scheme.error,
      TimerPhase.rest => scheme.primary,
      _ => scheme.tertiary,
    };
    final size = math.min(MediaQuery.sizeOf(context).width - 64, 320).toDouble();
    return SafeArea(
      child: Column(
        children: [
          const Spacer(),
          ProgressRing(
            progress: 1 - snapshot.phaseProgress,
            color: color,
            size: size,
            strokeWidth: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.phaseName(snapshot.phase),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  clockText(snapshot.phaseRemaining + const Duration(milliseconds: 999)),
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (snapshot.round > 0)
                  Text(
                    l10n.roundOf(snapshot.round, snapshot.rounds),
                    style: theme.textTheme.titleMedium,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                LinearProgressIndicator(
                  value: snapshot.totalProgress,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
                const SizedBox(height: 6),
                Text('${clockText(snapshot.elapsed)} / ${clockText(snapshot.total)}'),
              ],
            ),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton.filledTonal(
                tooltip: l10n.finish,
                iconSize: 28,
                onPressed: _finish,
                icon: const Icon(Icons.stop),
              ),
              FloatingActionButton.large(
                tooltip: snapshot.running ? l10n.pause : l10n.resume,
                onPressed: snapshot.finished ? null : _toggle,
                child: Icon(snapshot.running ? Icons.pause : Icons.play_arrow),
              ),
              IconButton.filledTonal(
                tooltip: l10n.skip,
                iconSize: 28,
                onPressed: snapshot.finished ? null : _skip,
                icon: const Icon(Icons.skip_next),
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

/// A label with − 0:30 + in 5-second steps.
class _SecondsRow extends StatelessWidget {
  const new({required this.label, required this.value, required this.min, required this.onChanged});

  final String label;
  final Duration value;
  final Duration min;
  final ValueChanged<Duration> onChanged;

  static const _step = Duration(seconds: 5);
  static const _max = Duration(minutes: 10);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.titleMedium)),
          IconButton.outlined(
            tooltip: l10n.decrease,
            onPressed: value - _step < min ? null : () => onChanged(value - _step),
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: 64,
            child: Text(
              clockText(value),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
          ),
          IconButton.outlined(
            tooltip: l10n.increase,
            onPressed: value + _step > _max ? null : () => onChanged(value + _step),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

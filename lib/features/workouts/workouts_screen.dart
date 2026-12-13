import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habits/app/providers.dart';
import 'package:habits/app/texts.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/workout.dart';
import 'package:habits/widgets/async_body.dart';
import 'package:material_ui/material_ui.dart';

class WorkoutsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.workoutsTitle)),
      body: AsyncBody(
        value: ref.watch(workoutsProvider),
        builder: (workouts) => _Workouts(workouts: workouts),
      ),
    );
  }
}

class _Workouts extends ConsumerWidget {
  const new({required this.workouts});

  /// Newest first.
  final List<Workout> workouts;

  static const _weeks = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final settings = ref.watch(currentSettingsProvider);
    final thisWeek = today.startOfWeek(settings.firstWeekday);
    final weekStarts = [for (var i = _weeks - 1; i >= 0; i--) thisWeek.minusDays(i * 7)];
    int minutesIn(Day start) => workouts
        .where((w) => w.day >= start && w.day < start.plusDays(7))
        .fold(0, (sum, w) => sum + w.minutes);
    final weekly = [for (final start in weekStarts) minutesIn(start)];
    final most = weekly.fold(1, (a, b) => a > b ? a : b);
    final thisWeekCount = workouts.where((w) => w.day >= thisWeek).length;
    final byDay = groupBy<Workout, Day>(workouts, (w) => w.day);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        Card(
          color: theme.colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.thisWeek, style: theme.textTheme.labelLarge),
                Text(l10n.minutesShort(weekly.last), style: theme.textTheme.headlineMedium),
                Text(l10n.workoutCount(thisWeekCount)),
                const SizedBox(height: 16),
                Text(l10n.weeklyMinutes, style: theme.textTheme.labelMedium),
                const SizedBox(height: 8),
                SizedBox(
                  height: 64,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final (i, minutes) in weekly.indexed)
                        Expanded(
                          child: Semantics(
                            label: l10n.weekBar(l10n.dayText(weekStarts[i]), minutes),
                            excludeSemantics: true,
                            child: Container(
                              height: 4 + 60 * minutes / most,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.onSecondaryContainer.withValues(
                                  alpha: i == weekly.length - 1 ? 0.9 : 0.4,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => context.go('/workouts/timer'),
                icon: const Icon(Icons.timer_outlined),
                label: Text(l10n.intervalTimer),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.go('/workouts/log'),
                icon: const Icon(Icons.edit_note),
                label: Text(l10n.logWorkout),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (workouts.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Text(l10n.noWorkouts, textAlign: TextAlign.center),
          ),
        for (final MapEntry(key: day, value: list) in byDay.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
            child: Text(l10n.dayText(day), style: theme.textTheme.titleSmall),
          ),
          for (final workout in list) _WorkoutTile(workout: workout, weightKg: settings.weightKg),
        ],
      ],
    );
  }
}

class _WorkoutTile extends ConsumerWidget {
  const new({required this.workout, required this.weightKg});

  final Workout workout;
  final double? weightKg;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(workout.startedAt));
    final weight = weightKg;
    final rounds = workout.rounds;
    final facts = [
      l10n.minutesShort(workout.minutes),
      if (rounds != null && rounds > 0) l10n.roundsDone(rounds),
      if (weight != null) l10n.calories(workout.calories(weight).round()),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Dismissible(
        key: ValueKey(workout.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.delete_outline),
        ),
        onDismissed: (_) async {
          final store = ref.read(storeProvider);
          final messenger = ScaffoldMessenger.of(context);
          await store.deleteWorkout(workout.id);
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(l10n.workoutDeleted),
                action: SnackBarAction(
                  label: l10n.undo,
                  onPressed: () => store.saveWorkout(workout),
                ),
              ),
            );
        },
        child: Card(
          child: ListTile(
            leading: CircleAvatar(child: Text(workout.type.emoji)),
            title: Text('${l10n.workoutName(workout.type)} · $time'),
            subtitle: Text(
              [facts.join('  ·  '), if (workout.note.isNotEmpty) workout.note].join('\n'),
            ),
            isThreeLine: workout.note.isNotEmpty,
          ),
        ),
      ),
    );
  }
}

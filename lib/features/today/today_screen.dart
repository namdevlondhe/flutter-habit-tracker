import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habits/app/day_plan.dart';
import 'package:habits/app/providers.dart';
import 'package:habits/app/sample_loader.dart';
import 'package:habits/app/texts.dart';
import 'package:habits/app/theme.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit_log.dart';
import 'package:habits/domain/insights.dart';
import 'package:habits/features/today/celebration.dart';
import 'package:habits/features/today/habit_tile.dart';
import 'package:habits/features/today/week_strip.dart';
import 'package:habits/widgets/async_body.dart';
import 'package:habits/widgets/progress_ring.dart';
import 'package:material_ui/material_ui.dart';

class TodayScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final day = ref.watch(selectedDayProvider);
    final logs = ref.watch(activeLogsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(day == today ? l10n.todayTitle : l10n.dayText(day)),
        actions: [
          if (day != today)
            TextButton.icon(
              onPressed: () => ref.read(selectedDayProvider.notifier).select(today),
              icon: const Icon(Icons.today),
              label: Text(l10n.backToToday),
            ),
        ],
      ),
      // The empty state has its own "New habit" button.
      floatingActionButton: logs.value?.isEmpty ?? true
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.go('/today/new'),
              icon: const Icon(Icons.add),
              label: Text(l10n.newHabit),
            ),
      body: AsyncBody(
        value: logs,
        builder: (logs) => logs.isEmpty
            ? const _Empty()
            : _DayView(
                logs: logs,
                day: day,
                today: today,
                firstWeekday: ref.watch(currentSettingsProvider).firstWeekday,
              ),
      ),
    );
  }
}

class _DayView extends ConsumerWidget {
  const new({
    required this.logs,
    required this.day,
    required this.today,
    required this.firstWeekday,
  });

  final List<HabitLog> logs;
  final Day day;
  final Day today;
  final int firstWeekday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final plan = planDay(logs, day, today, firstWeekday: firstWeekday);
    final scores = scoresBetween(logs, today.minusDays(6), today, today);
    return Celebration(
      active: day == today && plan.allDone,
      colors: [for (final log in logs) HabitColors.of(context, log.habit.color).accent],
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            sliver: SliverToBoxAdapter(
              child: WeekStrip(
                today: today,
                selected: day,
                scores: scores,
                onSelect: ref.read(selectedDayProvider.notifier).select,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            sliver: SliverToBoxAdapter(
              child: _Summary(plan: plan, isToday: day == today),
            ),
          ),
          _HabitList(items: plan.due),
          if (plan.others.isNotEmpty) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              sliver: SliverToBoxAdapter(
                child: Text(l10n.otherHabits, style: Theme.of(context).textTheme.titleSmall),
              ),
            ),
            _HabitList(items: plan.others, dimmed: true),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }
}

class _HabitList extends StatelessWidget {
  const new({required this.items, this.dimmed = false});

  final List<DayItem> items;
  final bool dimmed;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    sliver: SliverList.separated(
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) =>
          HabitTile(items[i], dimmed: dimmed, key: ValueKey(items[i].habit.id)),
    ),
  );
}

class _Summary extends StatelessWidget {
  const new({required this.plan, required this.isToday});

  final DayPlan plan;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final total = plan.due.length;
    final atRisk = plan.due.where((i) => i.streak.atRisk && !i.skipped).length;
    final (title, body) = switch (plan) {
      DayPlan(due: []) => (l10n.nothingDueTitle, l10n.nothingDueBody),
      DayPlan(allDone: true) => (l10n.allDoneTitle, l10n.allDoneBody),
      _ when !isToday => (l10n.dayProgress(plan.doneCount, total), l10n.pastDayBody),
      _ when atRisk > 0 => (l10n.dayProgress(plan.doneCount, total), l10n.atRiskBody(atRisk)),
      _ => (
        l10n.dayProgress(plan.doneCount, total),
        l10n.keepGoingBody(total - plan.finishedCount),
      ),
    };
    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ProgressRing(
              progress: total == 0 ? 0 : plan.finishedCount / total,
              color: theme.colorScheme.primary,
              trackColor: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.12),
              size: 64,
              strokeWidth: 6,
              child: Text(
                '${plan.doneCount}/$total',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  Text(
                    body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🌱', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(l10n.emptyTitle, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(l10n.emptyBody, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.go('/today/new'),
              icon: const Icon(Icons.add),
              label: Text(l10n.newHabit),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => loadSampleData(ref),
              icon: const Icon(Icons.auto_awesome),
              label: Text(l10n.loadSample),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habits/app/providers.dart';
import 'package:habits/app/texts.dart';
import 'package:habits/app/theme.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit_log.dart';
import 'package:habits/domain/insights.dart';
import 'package:habits/features/insights/heatmap.dart';
import 'package:habits/widgets/async_body.dart';
import 'package:material_ui/material_ui.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  var _days = 30;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.insightsTitle)),
      body: AsyncBody(
        value: ref.watch(activeLogsProvider),
        builder: (logs) {
          if (logs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.noInsights, textAlign: .center),
              ),
            );
          }
          return _Insights(logs: logs, days: _days, onDays: (days) => setState(() => _days = days));
        },
      ),
    );
  }
}

class _Insights extends ConsumerWidget {
  const new({required this.logs, required this.days, required this.onDays});

  final List<HabitLog> logs;
  final int days;
  final ValueChanged<int> onDays;

  static const _weeks = 26;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final firstWeekday = ref.watch(currentSettingsProvider).firstWeekday;
    final from = today.minusDays(days - 1);
    final summary = summarize(scoresBetween(logs, from, today, today));
    final heatmapStart = today.startOfWeek(firstWeekday).minusDays((_weeks - 1) * 7);
    final heatmapScores = scoresBetween(logs, heatmapStart, today, today);
    final weekdays = orderedWeekdays(firstWeekday);
    final bestWeekday = summary.bestWeekday;

    String percent(double? rate) => rate == null ? '–' : '${(rate * 100).round()}%';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        Center(
          child: SegmentedButton<int>(
            segments: [
              for (final d in const [7, 30, 90])
                ButtonSegment(value: d, label: Text(l10n.rangeDays(d))),
            ],
            selected: {days},
            onSelectionChanged: (selection) => onDays(selection.single),
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2,
          children: [
            _Figure(label: l10n.completion, value: percent(summary.rate)),
            _Figure(label: l10n.checkIns, value: '${summary.checkIns}'),
            _Figure(label: l10n.perfectDays, value: '${summary.perfectDays}'),
            _Figure(
              label: l10n.bestDay,
              value: bestWeekday == null ? '–' : l10n.weekdayShort(bestWeekday),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.heatmapTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                Heatmap(
                  scores: heatmapScores,
                  firstDay: heatmapStart,
                  weeks: _weeks,
                  today: today,
                  weekdayLabel: (row) => l10n.weekdayNarrow(weekdays[row]),
                  cellLabel: (day, score) =>
                      l10n.heatmapCell(l10n.dayText(day), score.done, score.due),
                ),
                const SizedBox(height: 8),
                HeatmapLegend(less: l10n.heatmapLess, more: l10n.heatmapMore),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.byWeekday, style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                SizedBox(
                  height: 120,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final weekday in weekdays)
                        Expanded(
                          child: _Bar(
                            ratio: summary.weekdayRates[weekday - 1],
                            label: l10n.weekdayShort(weekday),
                            highlight: weekday == bestWeekday,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(l10n.perHabit, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final log in logs)
          _HabitRow(log: log, from: from, today: today, firstWeekday: firstWeekday),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Semantics(
        label: '$label: $value',
        excludeSemantics: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.labelLarge),
              Text(value, style: theme.textTheme.headlineSmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const new({required this.ratio, required this.label, required this.highlight});

  final double? ratio;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final value = ratio ?? 0;
    return Semantics(
      label: '$label: ${ratio == null ? '–' : '${(value * 100).round()}%'}',
      excludeSemantics: true,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(end: value),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => Container(
              height: 4 + v * 84,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: highlight ? scheme.primary : scheme.primary.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(label, style: Theme.of(context).textTheme.labelSmall, maxLines: 1),
        ],
      ),
    );
  }
}

class _HabitRow extends StatelessWidget {
  const new({
    required this.log,
    required this.from,
    required this.today,
    required this.firstWeekday,
  });

  final HabitLog log;
  final Day from;
  final Day today;
  final int firstWeekday;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final habit = log.habit;
    final colors = HabitColors.of(context, habit.color);
    final rate = log.completionRate(from, today, today, firstWeekday: firstWeekday);
    final streak = log.streak(today, firstWeekday: firstWeekday);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          onTap: () => context.go('/today/habit/${habit.id}'),
          leading: CircleAvatar(backgroundColor: colors.container, child: Text(habit.emoji)),
          title: Text(habit.name),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: rate ?? 0,
                minHeight: 8,
                color: colors.accent,
                backgroundColor: colors.container,
              ),
            ),
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                rate == null ? '–' : '${(rate * 100).round()}%',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text('🔥 ${l10n.streakText(streak)}', style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
        ),
      ),
    );
  }
}

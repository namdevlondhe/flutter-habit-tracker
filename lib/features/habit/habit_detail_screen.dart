import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habits/app/providers.dart';
import 'package:habits/app/texts.dart';
import 'package:habits/app/theme.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/habit_log.dart';
import 'package:habits/features/habit/month_calendar.dart';
import 'package:habits/widgets/amount_sheet.dart';
import 'package:habits/widgets/async_body.dart';
import 'package:material_ui/material_ui.dart';

class HabitDetailScreen extends ConsumerWidget {
  const new({required this.id, super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncBody(
    value: ref.watch(logsProvider),
    builder: (logs) {
      final log = logs.firstWhereOrNull((l) => l.habit.id == id);
      if (log == null) {
        return Scaffold(
          appBar: AppBar(),
          body: Center(child: Text(context.l10n.habitNotFound)),
        );
      }
      return _Detail(log: log);
    },
  );
}

enum _Action { archive, delete }

class _Detail extends ConsumerWidget {
  const new({required this.log});

  final HabitLog log;

  Habit get habit => log.habit;

  Future<void> _onAction(BuildContext context, WidgetRef ref, _Action action) async {
    final store = ref.read(storeProvider);
    switch (action) {
      case _Action.archive:
        await store.setArchived(habit.id, archived: !habit.archived);
      case _Action.delete:
        final l10n = context.l10n;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.deleteHabitTitle(habit.name)),
            content: Text(l10n.deleteHabitBody),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
              FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.delete)),
            ],
          ),
        );
        if (confirmed != true || !context.mounted) return;
        context.pop();
        await store.deleteHabit(habit.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = HabitColors.of(context, habit.color);
    final today = ref.watch(todayProvider);
    final settings = ref.watch(currentSettingsProvider);
    final streak = log.streak(today, firstWeekday: settings.firstWeekday);
    final rate = log.completionRate(
      today.minusDays(29),
      today,
      today,
      firstWeekday: settings.firstWeekday,
    );
    final reminder = habit.reminder;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.medium(
            title: Text('${habit.emoji}  ${habit.name}'),
            backgroundColor: colors.container,
            foregroundColor: colors.onContainer,
            actions: [
              IconButton(
                tooltip: l10n.edit,
                onPressed: () => context.go('/today/habit/${habit.id}/edit'),
                icon: const Icon(Icons.edit_outlined),
              ),
              PopupMenuButton<_Action>(
                tooltip: l10n.moreActions,
                onSelected: (action) => _onAction(context, ref, action),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _Action.archive,
                    child: Text(habit.archived ? l10n.unarchive : l10n.archive),
                  ),
                  PopupMenuItem(value: _Action.delete, child: Text(l10n.delete)),
                ],
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.list(
              children: [
                if (habit.archived)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      color: theme.colorScheme.secondaryContainer,
                      child: ListTile(
                        leading: const Icon(Icons.inventory_2_outlined),
                        title: Text(l10n.archivedBanner),
                      ),
                    ),
                  ),
                Row(
                  children: [
                    _Stat(label: l10n.currentStreak, value: l10n.streakText(streak), icon: '🔥'),
                    _Stat(label: l10n.bestStreak, value: l10n.bestStreakText(streak), icon: '🏆'),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _Stat(
                      label: l10n.last30Days,
                      value: rate == null ? '–' : '${(rate * 100).round()}%',
                      icon: '📈',
                    ),
                    _Stat(
                      label: l10n.timesDone,
                      value: '${log.doneBetween(habit.startDay, today)}',
                      icon: '✅',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        MonthCalendar(
                          log: log,
                          today: today,
                          firstWeekday: settings.firstWeekday,
                          onTapDay: (day) => showAmountSheet(context, log, day),
                        ),
                        Text(l10n.calendarHint, style: theme.textTheme.bodySmall),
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
                        Text(l10n.weeklyChart, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 12),
                        WeeklyBars(log: log, today: today, firstWeekday: settings.firstWeekday),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.event_repeat),
                        title: Text(
                          l10n.scheduleText(habit.schedule, firstWeekday: settings.firstWeekday),
                        ),
                        subtitle: switch (habit.kind) {
                          HabitKind.check => null,
                          HabitKind.count => Text(
                            l10n.goalCount(habit.target, habit.unit ?? l10n.defaultUnit),
                          ),
                          HabitKind.minutes => Text(l10n.goalMinutes(habit.target)),
                        },
                      ),
                      ListTile(
                        leading: Icon(
                          reminder == null ? Icons.notifications_off_outlined : Icons.alarm,
                        ),
                        title: Text(
                          reminder == null
                              ? l10n.noReminder
                              : l10n.reminderAt(
                                  MaterialLocalizations.of(context).formatTimeOfDay(
                                    TimeOfDay(hour: reminder.hour, minute: reminder.minute),
                                  ),
                                ),
                        ),
                      ),
                      if (habit.linkWorkouts)
                        ListTile(
                          leading: const Icon(Icons.fitness_center),
                          title: Text(l10n.linkedWorkouts),
                        ),
                      ListTile(
                        leading: const Icon(Icons.flag_outlined),
                        title: Text(l10n.startedOn(l10n.dayText(habit.startDay))),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const new({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final String icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Semantics(
            label: '$label: $value',
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$icon  $label', style: theme.textTheme.labelLarge),
                const SizedBox(height: 4),
                Text(value, style: theme.textTheme.headlineSmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

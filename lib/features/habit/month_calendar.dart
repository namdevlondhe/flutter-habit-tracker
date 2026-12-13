import 'package:habits/app/texts.dart';
import 'package:habits/app/theme.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit_log.dart';
import 'package:habits/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// A month of one habit's days, marked done, partial, rest, missed or open.
class MonthCalendar extends StatefulWidget {
  const new({
    required this.log,
    required this.today,
    required this.firstWeekday,
    required this.onTapDay,
    super.key,
  });

  final HabitLog log;
  final Day today;
  final int firstWeekday;
  final ValueChanged<Day> onTapDay;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  late Day _month = widget.today.firstOfMonth;

  Day _shift(int months) => Day(_month.year, _month.month + months, 1);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final first = _month.startOfWeek(widget.firstWeekday);
    final last = _month.plusDays(_month.daysInMonth - 1);
    final weeks = (first.daysUntil(last) ~/ 7) + 1;
    final canGoBack = _month > widget.log.habit.startDay.firstOfMonth;
    final canGoForward = _month < widget.today.firstOfMonth;

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: l10n.previousMonth,
              onPressed: canGoBack ? () => setState(() => _month = _shift(-1)) : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                l10n.monthText(_month),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: l10n.nextMonth,
              onPressed: canGoForward ? () => setState(() => _month = _shift(1)) : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        Row(
          children: [
            for (final weekday in orderedWeekdays(widget.firstWeekday))
              Expanded(
                child: ExcludeSemantics(
                  child: Text(
                    l10n.weekdayNarrow(weekday),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var week = 0; week < weeks; week++)
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(child: _cell(context, l10n, first.plusDays(week * 7 + i))),
            ],
          ),
      ],
    );
  }

  Widget _cell(BuildContext context, AppLocalizations l10n, Day day) {
    if (day.month != _month.month) return const SizedBox(height: 44);
    final theme = Theme.of(context);
    final colors = HabitColors.of(context, widget.log.habit.color);
    final mark = widget.log.markOn(day, widget.today);
    final (fill, border, text, state) = switch (mark) {
      DayMark.done => (colors.accent, null, _on(colors.accent), l10n.markDoneState),
      DayMark.partial => (colors.container, null, colors.onContainer, l10n.markPartialState),
      DayMark.skipped => (
        null,
        theme.colorScheme.outline,
        theme.colorScheme.outline,
        l10n.markSkippedState,
      ),
      DayMark.missed => (null, null, theme.colorScheme.error, l10n.markMissedState),
      DayMark.open => (null, colors.accent, theme.colorScheme.onSurface, l10n.markOpenState),
      DayMark.notDue => (null, null, theme.colorScheme.onSurfaceVariant, l10n.markNotDueState),
      DayMark.outside => (null, null, theme.colorScheme.onSurface.withValues(alpha: 0.3), null),
    };
    final tappable = mark != DayMark.outside;
    return Semantics(
      button: tappable,
      label: [l10n.dayText(day), ?state].join(', '),
      excludeSemantics: true,
      child: InkResponse(
        onTap: tappable ? () => widget.onTapDay(day) : null,
        radius: 22,
        child: SizedBox(
          height: 44,
          child: Center(
            child: Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: fill,
                border: border == null ? null : Border.all(color: border, width: 1.5),
              ),
              child: Text(
                '${day.day}',
                style: TextStyle(
                  color: text,
                  fontWeight: day == widget.today ? FontWeight.bold : null,
                  decoration: mark == DayMark.skipped ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Color _on(Color color) =>
      ThemeData.estimateBrightnessForColor(color) == Brightness.dark ? Colors.white : Colors.black;
}

/// Done days per week for the last twelve weeks.
class WeeklyBars extends StatelessWidget {
  const new({required this.log, required this.today, required this.firstWeekday, super.key});

  final HabitLog log;
  final Day today;
  final int firstWeekday;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = HabitColors.of(context, log.habit.color);
    final thisWeek = today.startOfWeek(firstWeekday);
    final weeks = [for (var i = 11; i >= 0; i--) thisWeek.minusDays(i * 7)];
    final counts = [for (final week in weeks) log.doneBetween(week, week.plusDays(6))];
    const maxHeight = 96.0;
    return SizedBox(
      height: maxHeight + 20,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, week) in weeks.indexed)
            Expanded(
              child: Semantics(
                label: l10n.weekBar(l10n.dayText(week), counts[i]),
                excludeSemantics: true,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: counts[i] / 7),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => Container(
                        height: 4 + value * (maxHeight - 4),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: i == weeks.length - 1
                              ? colors.accent
                              : colors.accent.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('${counts[i]}', style: Theme.of(context).textTheme.labelSmall),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

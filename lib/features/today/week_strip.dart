import 'package:habits/app/texts.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/insights.dart';
import 'package:habits/widgets/progress_ring.dart';
import 'package:material_ui/material_ui.dart';

/// The last seven days, each with a ring for how much got done. Tap a day to
/// see or fix it.
class WeekStrip extends StatelessWidget {
  const new({
    required this.today,
    required this.selected,
    required this.scores,
    required this.onSelect,
    super.key,
  });

  final Day today;
  final Day selected;
  final Map<Day, DayScore> scores;
  final ValueChanged<Day> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final day in today.minusDays(6).through(today))
          Expanded(
            child: Semantics(
              button: true,
              selected: day == selected,
              label: l10n.dayText(day),
              excludeSemantics: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onSelect(day),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      Text(
                        l10n.weekdayNarrow(day.weekday),
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 6),
                      ProgressRing(
                        progress: scores[day]?.ratio ?? 0,
                        color: scheme.primary,
                        size: 38,
                        strokeWidth: 3,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: day == selected ? scheme.primary : Colors.transparent,
                          ),
                          child: Text(
                            '${day.day}',
                            style: TextStyle(
                              fontWeight: day == today ? FontWeight.bold : null,
                              color: day == selected ? scheme.onPrimary : scheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

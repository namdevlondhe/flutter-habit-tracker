import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habits/app/day_plan.dart';
import 'package:habits/app/providers.dart';
import 'package:habits/app/texts.dart';
import 'package:habits/app/theme.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/widgets/amount_sheet.dart';
import 'package:habits/widgets/progress_ring.dart';
import 'package:material_ui/material_ui.dart';

/// A habit on the Today screen: tap for details, use the button to check in,
/// long-press to set an amount or mark a rest day.
class HabitTile extends ConsumerWidget {
  const new(this.item, {super.key, this.dimmed = false});

  final DayItem item;
  final bool dimmed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final habit = item.habit;
    final colors = HabitColors.of(context, habit.color);
    final theme = Theme.of(context);
    final details = [
      if (item.skipped) l10n.restDay,
      if (habit.isWeekly) l10n.weekProgress(item.week.done, item.week.target),
      ?l10n.amountText(habit, item.amount),
    ];
    final streak = item.streak;

    return Opacity(
      opacity: dimmed || item.skipped ? 0.6 : 1,
      child: Card(
        child: InkWell(
          onTap: () => context.go('/today/habit/${habit.id}'),
          onLongPress: () => showAmountSheet(context, item.log, item.day),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Row(
              children: [
                ProgressRing(
                  progress: item.progress,
                  color: colors.accent,
                  size: 52,
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: colors.container,
                    child: Text(habit.emoji, style: const TextStyle(fontSize: 20)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        style: theme.textTheme.titleMedium,
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text.rich(
                        TextSpan(
                          children: [
                            if (streak.current > 0)
                              TextSpan(
                                text: '🔥 ${l10n.streakText(streak)}',
                                style: TextStyle(
                                  color: streak.atRisk ? theme.colorScheme.error : null,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            if (streak.current > 0 && details.isNotEmpty)
                              const TextSpan(text: '  ·  '),
                            TextSpan(text: details.join('  ·  ')),
                          ],
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: .ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _CheckInButton(item: item, color: colors.accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckInButton extends ConsumerWidget {
  const new({required this.item, required this.color});

  final DayItem item;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final habit = item.habit;
    final store = ref.read(storeProvider);
    final manual = item.log.manualAmountOn(item.day);

    Future<void> toggle() async {
      unawaited(HapticFeedback.lightImpact());
      if (!item.done) {
        await store.setAmount(habit.id, item.day, habit.target);
        return;
      }
      await store.setAmount(habit.id, item.day, 0);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.undone(habit.name)),
            action: SnackBarAction(
              label: l10n.undo,
              onPressed: () => store.setAmount(habit.id, item.day, manual),
            ),
          ),
        );
    }

    return switch (habit.kind) {
      HabitKind.check => _DoneCircle(
        done: item.done,
        color: color,
        label: item.done ? l10n.markNotDone(habit.name) : l10n.markDone(habit.name),
        onPressed: toggle,
      ),
      HabitKind.count when !item.done => IconButton.filledTonal(
        tooltip: l10n.addOne(habit.name),
        icon: const Icon(Icons.add),
        onPressed: () async {
          unawaited(HapticFeedback.selectionClick());
          await store.addAmount(habit.id, item.day, 1);
        },
      ),
      HabitKind.minutes when !item.done => IconButton.filledTonal(
        tooltip: l10n.logMinutes(habit.name),
        icon: const Icon(Icons.more_time),
        onPressed: () => showAmountSheet(context, item.log, item.day),
      ),
      _ => _DoneCircle(
        done: true,
        color: color,
        label: l10n.logMinutes(habit.name),
        onPressed: () => showAmountSheet(context, item.log, item.day),
      ),
    };
  }
}

/// A round check button that pops when it fills.
class _DoneCircle extends StatelessWidget {
  const new({
    required this.done,
    required this.color,
    required this.label,
    required this.onPressed,
  });

  final bool done;
  final Color color;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final onColor = ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black;
    // Its own node with its own tap, so a screen reader can tick the habit
    // instead of only opening it.
    return Semantics(
      container: true,
      button: true,
      checked: done,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onPressed,
        radius: 28,
        child: TweenAnimationBuilder<double>(
          key: ValueKey(done),
          tween: Tween(begin: done ? 0.6 : 1, end: 1),
          duration: const Duration(milliseconds: 380),
          curve: Curves.elasticOut,
          builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 40,
            height: 40,
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? color : Colors.transparent,
              border: Border.all(color: color, width: 2),
            ),
            child: done ? Icon(Icons.check, color: onColor) : null,
          ),
        ),
      ),
    );
  }
}

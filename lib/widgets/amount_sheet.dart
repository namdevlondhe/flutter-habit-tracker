import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habits/app/providers.dart';
import 'package:habits/app/texts.dart';
import 'package:habits/app/theme.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/habit_log.dart';
import 'package:material_ui/material_ui.dart';

/// Sets a habit's amount for [day], or marks it as a rest day.
Future<void> showAmountSheet(BuildContext context, HabitLog log, Day day) =>
    showModalBottomSheet<void>(
      context: context,
      // Over the navigation bar too, like the dialogs.
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => AmountSheet(log: log, day: day),
    );

class AmountSheet extends ConsumerStatefulWidget {
  const new({required this.log, required this.day, super.key});

  final HabitLog log;
  final Day day;

  @override
  ConsumerState<AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends ConsumerState<AmountSheet> {
  late int _amount = widget.log.manualAmountOn(widget.day);
  late bool _skipped = widget.log.isSkipped(widget.day);

  Habit get _habit => widget.log.habit;

  int get _step => _habit.kind == HabitKind.minutes ? 5 : 1;

  int get _fromWorkouts => widget.log.workoutMinutesOn(widget.day);

  bool get _done => _habit.isDone(_amount + _fromWorkouts);

  Future<void> _save() async {
    final store = ref.read(storeProvider);
    await store.setAmount(_habit.id, widget.day, _amount);
    if (_skipped && !_done) {
      await store.setSkipped(_habit.id, widget.day, skipped: true);
    } else if (widget.log.isSkipped(widget.day)) {
      await store.setSkipped(_habit.id, widget.day, skipped: false);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = HabitColors.of(context, _habit.color);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${_habit.emoji}  ${l10n.amountSheetTitle(_habit.name, l10n.dayText(widget.day))}',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            if (_habit.kind == HabitKind.check)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.doneSwitch),
                value: _done,
                onChanged: (on) => setState(() => _amount = on ? _habit.target : 0),
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.outlined(
                    tooltip: l10n.decrease,
                    onPressed: _amount == 0
                        ? null
                        : () => setState(() => _amount = (_amount - _step).clamp(0, 9999)),
                    icon: const Icon(Icons.remove),
                  ),
                  SizedBox(
                    width: 120,
                    child: Text(
                      '$_amount',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.displayMedium?.copyWith(color: colors.accent),
                    ),
                  ),
                  IconButton.outlined(
                    tooltip: l10n.increase,
                    onPressed: () => setState(() => _amount = (_amount + _step).clamp(0, 9999)),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              Text(
                l10n.amountText(_habit, _amount + _fromWorkouts)!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              if (_fromWorkouts > 0)
                Text(
                  l10n.fromWorkouts(_fromWorkouts),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              if (_habit.kind == HabitKind.minutes)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      for (final minutes in const [10, 15, 30])
                        ActionChip(
                          label: Text('+$minutes'),
                          onPressed: () => setState(() => _amount += minutes),
                        ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.restDaySwitch),
              subtitle: Text(l10n.restDayHint),
              value: _skipped && !_done,
              onChanged: _done ? null : (on) => setState(() => _skipped = on),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: Text(l10n.save)),
          ],
        ),
      ),
    );
  }
}

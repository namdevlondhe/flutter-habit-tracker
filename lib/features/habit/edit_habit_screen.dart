import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habits/app/providers.dart';
import 'package:habits/app/texts.dart';
import 'package:habits/app/theme.dart';
import 'package:habits/domain/habit.dart';
import 'package:material_ui/material_ui.dart';

/// Creates a habit, or edits the one with [id].
class EditHabitScreen extends ConsumerStatefulWidget {
  const new({super.key, this.id});

  final int? id;

  @override
  ConsumerState<EditHabitScreen> createState() => _EditHabitScreenState();
}

enum _When { daily, days, weekly }

class _EditHabitScreenState extends ConsumerState<EditHabitScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _unit = TextEditingController();
  Habit? _original;
  String _emoji = habitEmoji.first;
  int _color = habitPalette.first;
  HabitKind _kind = HabitKind.check;
  var _target = 1;
  _When _when = _When.daily;
  var _weekdays = <int>{DateTime.monday, DateTime.wednesday, DateTime.friday};
  var _timesPerWeek = 3;
  ClockTime? _reminder;
  var _linkWorkouts = false;
  var _daysError = false;

  @override
  void initState() {
    super.initState();
    final logs = ref.read(logsProvider).value ?? const [];
    final habit = logs.firstWhereOrNull((l) => l.habit.id == widget.id)?.habit;
    if (habit == null) {
      // A colour not used yet, so a new habit stands out.
      final used = {for (final log in logs) log.habit.color};
      _color = habitPalette.firstWhere((c) => !used.contains(c), orElse: () => habitPalette.first);
      return;
    }
    _original = habit;
    _name.text = habit.name;
    _unit.text = habit.unit ?? '';
    _emoji = habit.emoji;
    _color = habit.color;
    _kind = habit.kind;
    _target = habit.target;
    _reminder = habit.reminder;
    _linkWorkouts = habit.linkWorkouts;
    switch (habit.schedule) {
      case Daily():
        _when = _When.daily;
      case OnWeekdays(:final weekdays):
        _when = _When.days;
        _weekdays = {...weekdays};
      case TimesPerWeek(:final times):
        _when = _When.weekly;
        _timesPerWeek = times;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    super.dispose();
  }

  void _setKind(HabitKind kind) => setState(() {
    _kind = kind;
    _target = switch (kind) {
      HabitKind.check => 1,
      HabitKind.count => _target > 1 && _target < 100 ? _target : 8,
      // The minutes stepper moves in fives.
      HabitKind.minutes => _target >= 5 && _target % 5 == 0 ? _target : 20,
    };
  });

  Future<void> _pickTime() async {
    final current = _reminder ?? const ClockTime(9, 0);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (picked != null) setState(() => _reminder = ClockTime(picked.hour, picked.minute));
  }

  Future<void> _save() async {
    final daysOk = _when != _When.days || _weekdays.isNotEmpty;
    setState(() => _daysError = !daysOk);
    if (!_form.currentState!.validate() || !daysOk) return;
    final today = ref.read(todayProvider);
    final unit = _unit.text.trim();
    final habit = Habit(
      id: _original?.id ?? 0,
      name: _name.text.trim(),
      emoji: _emoji,
      color: _color,
      kind: _kind,
      target: _target,
      unit: _kind == HabitKind.count && unit.isNotEmpty ? unit : null,
      schedule: switch (_when) {
        _When.daily => const Daily(),
        _When.days => OnWeekdays(_weekdays),
        _When.weekly => TimesPerWeek(_timesPerWeek),
      },
      reminder: _reminder,
      startDay: _original?.startDay ?? today,
      linkWorkouts: _kind == HabitKind.minutes && _linkWorkouts,
      archived: _original?.archived ?? false,
      sortOrder: _original?.sortOrder ?? 0,
    );
    await ref.read(storeProvider).saveHabit(habit);
    final reminders = ref.read(remindersProvider);
    if (habit.reminder != null && reminders.supported) await reminders.requestPermission();
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final firstWeekday = ref.watch(currentSettingsProvider).firstWeekday;
    final remindersSupported = ref.watch(remindersProvider).supported;
    final colors = HabitColors.of(context, _color);

    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_original == null ? l10n.newHabit : l10n.editHabitTitle),
        actions: [TextButton(onPressed: _save, child: Text(l10n.save))],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: colors.container,
                  child: Text(_emoji, style: const TextStyle(fontSize: 28)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _name,
                    autofocus: _original == null,
                    maxLength: 60,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(labelText: l10n.nameLabel, hintText: l10n.nameHint),
                    validator: (value) => (value ?? '').trim().isEmpty ? l10n.nameRequired : null,
                  ),
                ),
              ],
            ),
            section(
              l10n.iconLabel,
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final emoji in habitEmoji)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(emoji, style: const TextStyle(fontSize: 20)),
                          selected: emoji == _emoji,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _emoji = emoji),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            section(
              l10n.colorLabel,
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final (i, color) in habitPalette.indexed)
                    Semantics(
                      button: true,
                      selected: color == _color,
                      label: l10n.colorName(i + 1),
                      excludeSemantics: true,
                      child: InkResponse(
                        onTap: () => setState(() => _color = color),
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: HabitColors.of(context, color).accent,
                          child: color == _color
                              ? const Icon(Icons.check, color: Colors.white)
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            section(
              l10n.measureLabel,
              SegmentedButton<HabitKind>(
                segments: [
                  ButtonSegment(value: HabitKind.check, label: Text(l10n.kindCheck)),
                  ButtonSegment(value: HabitKind.count, label: Text(l10n.kindCount)),
                  ButtonSegment(value: HabitKind.minutes, label: Text(l10n.kindMinutes)),
                ],
                selected: {_kind},
                onSelectionChanged: (kinds) => _setKind(kinds.single),
              ),
            ),
            if (_kind != HabitKind.check)
              section(
                l10n.targetLabel,
                Row(
                  children: [
                    _Stepper(
                      value: _target,
                      min: _kind == HabitKind.minutes ? 5 : 2,
                      max: _kind == HabitKind.minutes ? 600 : 99,
                      step: _kind == HabitKind.minutes ? 5 : 1,
                      format: _kind == HabitKind.minutes ? l10n.minutesShort : null,
                      onChanged: (value) => setState(() => _target = value),
                    ),
                    if (_kind == HabitKind.count) ...[
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _unit,
                          maxLength: 20,
                          decoration: InputDecoration(
                            labelText: l10n.unitLabel,
                            hintText: l10n.unitHint,
                            counterText: '',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            if (_kind == HabitKind.minutes)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.linkWorkoutsLabel),
                subtitle: Text(l10n.linkWorkoutsHint),
                value: _linkWorkouts,
                onChanged: (on) => setState(() => _linkWorkouts = on),
              ),
            section(
              l10n.scheduleLabel,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SegmentedButton<_When>(
                    segments: [
                      ButtonSegment(value: _When.daily, label: Text(l10n.scheduleDaily)),
                      ButtonSegment(value: _When.days, label: Text(l10n.scheduleOnDays)),
                      ButtonSegment(value: _When.weekly, label: Text(l10n.schedulePerWeek)),
                    ],
                    selected: {_when},
                    onSelectionChanged: (when) => setState(() => _when = when.single),
                  ),
                  const SizedBox(height: 12),
                  if (_when == _When.days) ...[
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final weekday in orderedWeekdays(firstWeekday))
                          FilterChip(
                            label: Text(l10n.weekdayShort(weekday)),
                            selected: _weekdays.contains(weekday),
                            onSelected: (on) => setState(() {
                              on ? _weekdays.add(weekday) : _weekdays.remove(weekday);
                              _daysError = false;
                            }),
                          ),
                      ],
                    ),
                    if (_daysError)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          l10n.pickDays,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                  ],
                  if (_when == _When.weekly)
                    Row(
                      children: [
                        Text(l10n.timesPerWeekLabel),
                        const Spacer(),
                        _Stepper(
                          value: _timesPerWeek,
                          min: 1,
                          max: 6,
                          onChanged: (value) => setState(() => _timesPerWeek = value),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            section(
              l10n.reminderLabel,
              remindersSupported
                  ? Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickTime,
                            icon: const Icon(Icons.alarm),
                            label: Text(
                              _reminder == null
                                  ? l10n.reminderOff
                                  : MaterialLocalizations.of(context).formatTimeOfDay(
                                      TimeOfDay(hour: _reminder!.hour, minute: _reminder!.minute),
                                    ),
                            ),
                          ),
                        ),
                        if (_reminder != null)
                          IconButton(
                            tooltip: l10n.clear,
                            onPressed: () => setState(() => _reminder = null),
                            icon: const Icon(Icons.close),
                          ),
                      ],
                    )
                  : Text(l10n.remindersOnlyAndroid, style: theme.textTheme.bodyMedium),
            ),
            const SizedBox(height: 32),
            FilledButton(onPressed: _save, child: Text(l10n.save)),
          ],
        ),
      ),
    );
  }
}

/// − value + with bounds.
class _Stepper extends StatelessWidget {
  const new({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
    this.format,
  });

  final int value;
  final int min;
  final int max;
  final int step;
  final String Function(int value)? format;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          tooltip: l10n.decrease,
          onPressed: value - step < min ? null : () => onChanged(value - step),
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 72,
          child: Text(
            format?.call(value) ?? '$value',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        IconButton.outlined(
          tooltip: l10n.increase,
          onPressed: value + step > max ? null : () => onChanged(value + step),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

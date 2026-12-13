import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habits/app/providers.dart';
import 'package:habits/app/texts.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/workout.dart';
import 'package:material_ui/material_ui.dart';

/// Logs a workout done without the timer.
class LogWorkoutScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<LogWorkoutScreen> createState() => _LogWorkoutScreenState();
}

class _LogWorkoutScreenState extends ConsumerState<LogWorkoutScreen> {
  final _note = TextEditingController();
  WorkoutType _type = WorkoutType.run;
  var _minutes = 30;
  late DateTime _startedAt = () {
    // Default: the workout just ended.
    final now = ref.read(clockProvider)();
    return now.subtract(const Duration(minutes: 30));
  }();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = ref.read(todayProvider).toDateTime();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startedAt,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today,
    );
    if (picked == null) return;
    setState(() {
      _startedAt = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _startedAt.hour,
        _startedAt.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startedAt),
    );
    if (picked == null) return;
    setState(() {
      _startedAt = DateTime(
        _startedAt.year,
        _startedAt.month,
        _startedAt.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _save() async {
    await ref
        .read(storeProvider)
        .saveWorkout(
          Workout(
            type: _type,
            startedAt: _startedAt,
            duration: Duration(minutes: _minutes),
            note: _note.text.trim(),
          ),
        );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.logWorkout),
        actions: [TextButton(onPressed: _save, child: Text(l10n.save))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
          const SizedBox(height: 20),
          Text(l10n.startedLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.event),
                  label: Text(l10n.dayText(Day.of(_startedAt))),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.schedule),
                  label: Text(
                    MaterialLocalizations.of(context)
                        .formatTimeOfDay(TimeOfDay.fromDateTime(_startedAt)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(l10n.durationLabel, style: theme.textTheme.titleSmall),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: _minutes.toDouble(),
                  min: 5,
                  max: 180,
                  divisions: 35,
                  label: l10n.minutesShort(_minutes),
                  onChanged: (value) => setState(() => _minutes = value.round()),
                ),
              ),
              SizedBox(
                width: 72,
                child: Text(l10n.minutesShort(_minutes), style: theme.textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            maxLength: 200,
            maxLines: 2,
            decoration: InputDecoration(labelText: l10n.noteLabel),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: Text(l10n.save)),
        ],
      ),
    );
  }
}

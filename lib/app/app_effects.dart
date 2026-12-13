import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habits/app/day_plan.dart';
import 'package:habits/app/providers.dart';
import 'package:habits/app/router.dart';
import 'package:habits/app/texts.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/habit_log.dart';
import 'package:habits/domain/reminder_plan.dart';
import 'package:habits/domain/settings.dart';
import 'package:habits/l10n/app_localizations.dart';
import 'package:habits/platform/host_api.g.dart';
import 'package:habits/platform/reminders.dart';
import 'package:material_ui/material_ui.dart';

/// Work that follows the data rather than a screen: the home-screen widget,
/// reminders, widget taps waiting to be saved, and notification responses.
class AppEffects extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppEffects> createState() => _AppEffectsState();
}

class _AppEffectsState extends ConsumerState<AppEffects> with WidgetsBindingObserver {
  final _subscriptions = <StreamSubscription<Object?>>[];
  Timer? _debounce;
  WidgetSnapshot? _lastWidget;
  String? _lastReminders;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final bridge = ref.read(hostBridgeProvider);
    final reminders = ref.read(remindersProvider);
    _subscriptions
      ..add(bridge.widgetTapsQueued.listen((_) => _saveWidgetTaps()))
      ..add(reminders.responses.listen(_onReminder));
    unawaited(_saveWidgetTaps());
    unawaited(reminders.launchResponse().then((r) => r == null ? null : _onReminder(r)));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    ref.read(todayProvider.notifier).refresh();
    ref
      ..invalidate(notificationsAllowedProvider)
      ..invalidate(onTimeRemindersProvider);
    unawaited(_saveWidgetTaps());
    // Exact alarms may have been allowed meanwhile: reschedule if so.
    _scheduleSync();
  }

  /// Applies taps made on the home-screen widget, on the day they were made.
  Future<void> _saveWidgetTaps() async {
    final taps = await ref.read(hostBridgeProvider).takePendingCheckIns();
    final store = ref.read(storeProvider);
    for (final tap in taps) {
      await store.addAmount(tap.habitId, Day.fromEpochDay(tap.epochDay), tap.delta);
    }
  }

  Future<void> _onReminder(ReminderResponse response) async {
    switch (response) {
      case ReminderOpened(:final habitId):
        ref.read(routerProvider).go('/today/habit/$habitId');
      case ReminderDone(:final habitId):
        await markDoneFromReminder(ref.read(storeProvider), habitId, ref.read(todayProvider));
    }
  }

  /// Pushes the widget snapshot and reminders after the data settles.
  void _scheduleSync() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _sync);
  }

  Future<void> _sync() async {
    if (!mounted) return;
    final logs = ref.read(activeLogsProvider).value;
    if (logs == null) return;
    final l10n = AppLocalizations.of(context);
    final today = ref.read(todayProvider);
    final settings = ref.read(currentSettingsProvider);

    final bridge = ref.read(hostBridgeProvider);
    if (bridge.hasHomeWidget) {
      final snapshot = widgetSnapshot(l10n, logs, today, settings.firstWeekday);
      if (snapshot != _lastWidget) {
        _lastWidget = snapshot;
        await bridge.updateWidget(snapshot);
      }
    }

    final reminders = ref.read(remindersProvider);
    if (reminders.supported) {
      final scheduled = settings.remindersOn
          ? scheduledReminders(l10n, logs, ref.read(clockProvider)(), settings)
          : const <ScheduledReminder>[];
      final onTime = await reminders.onTime();
      if (!mounted) return;
      final key = [
        l10n.localeName,
        '$onTime',
        for (final r in scheduled) '${r.plan}|${r.title}|${r.body}',
      ].join('\n');
      if (key != _lastReminders) {
        _lastReminders = key;
        await reminders.replaceAll(
          scheduled,
          texts: (
            channelName: l10n.reminderChannelName,
            channelDescription: l10n.reminderChannelDescription,
            doneLabel: l10n.reminderDone,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounce?.cancel();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(activeLogsProvider, (_, _) => _scheduleSync())
      ..listen(todayProvider, (_, _) => _scheduleSync())
      ..listen(currentSettingsProvider, (_, _) => _scheduleSync());
    return widget.child;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The language may have changed: widget and reminder texts follow it.
    _scheduleSync();
  }
}

/// Today's due habits for the home-screen widget.
WidgetSnapshot widgetSnapshot(
  AppLocalizations l10n,
  List<HabitLog> logs,
  Day today,
  int firstWeekday,
) {
  final plan = planDay(logs, today, today, firstWeekday: firstWeekday);
  return WidgetSnapshot(
    epochDay: today.epochDay,
    title: l10n.widgetTitle,
    emptyText: l10n.widgetEmpty,
    staleText: l10n.widgetStale,
    habits: [
      for (final item in plan.due)
        WidgetHabit(
          id: item.habit.id,
          emoji: item.habit.emoji,
          name: item.habit.name,
          color: item.habit.color,
          amount: item.amount,
          target: item.habit.target,
          tap: switch (item.habit.kind) {
            HabitKind.check => WidgetTap.toggle,
            HabitKind.count => WidgetTap.increment,
            HabitKind.minutes => WidgetTap.open,
          },
          // The widget draws the amount itself, so it stays right after a tap
          // made while the app is closed.
          progressText: item.skipped
              ? l10n.restDay
              : item.streak.current > 0
              ? '🔥 ${l10n.streakText(item.streak)}'
              : '',
        ),
    ],
  );
}

/// The reminders for every habit, with their texts.
List<ScheduledReminder> scheduledReminders(
  AppLocalizations l10n,
  List<HabitLog> logs,
  DateTime now,
  AppSettings settings,
) => [
  for (final log in logs)
    for (final plan in planReminders(log, now, firstWeekday: settings.firstWeekday))
      ScheduledReminder(
        plan: plan,
        title: '${log.habit.emoji} ${log.habit.name}',
        body: switch (log.habit.kind) {
          HabitKind.check => l10n.reminderBodyCheck,
          HabitKind.count => l10n.reminderBodyAmount(
            log.habit.target,
            log.habit.unit ?? l10n.defaultUnit,
          ),
          HabitKind.minutes => l10n.reminderBodyMinutes(log.habit.target),
        },
      ),
];

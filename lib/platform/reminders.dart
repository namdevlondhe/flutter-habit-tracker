import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart' hide Day;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:habits/data/database.dart';
import 'package:habits/data/habit_store.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/reminder_plan.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// A reminder ready to schedule, with its text in the user's language.
final class ScheduledReminder {
  const new({required this.plan, required this.title, required this.body});

  final ReminderPlan plan;
  final String title;
  final String body;
}

/// What the user did with a notification.
sealed class ReminderResponse {
  const new(this.habitId);

  final int habitId;
}

/// Tapped the notification: show the habit.
final class ReminderOpened extends ReminderResponse {
  const new(super.habitId);
}

/// Pressed "Done" while the app was running.
final class ReminderDone extends ReminderResponse {
  const new(super.habitId);
}

/// Schedules habit reminders with the platform.
abstract interface class Reminders {
  /// False on the web, where pages can't schedule notifications.
  bool get supported;

  /// Asks for the notification permission where Android needs it (13+).
  Future<bool> requestPermission();

  /// Whether Android lets the app post notifications right now.
  Future<bool> permitted();

  /// Whether reminders arrive on time. Without the "Alarms & reminders"
  /// access, Android may deliver them up to an hour late.
  Future<bool> onTime();

  /// Opens the system screen that grants on-time reminders.
  Future<void> requestOnTime();

  /// Replaces every scheduled reminder with [reminders]. The texts name the
  /// notification channel and the "Done" button in the user's language.
  Future<void> replaceAll(List<ScheduledReminder> reminders, {required ReminderTexts texts});

  /// Taps and "Done" presses while the app is running.
  Stream<ReminderResponse> get responses;

  /// The notification tap that started the app, if any.
  Future<ReminderResponse?> launchResponse();
}

/// No reminders: the web, and tests.
final class NoReminders implements Reminders {
  const new();

  @override
  bool get supported => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<bool> permitted() async => false;

  @override
  Future<bool> onTime() async => false;

  @override
  Future<void> requestOnTime() async {}

  @override
  Future<void> replaceAll(
    List<ScheduledReminder> reminders, {
    required ReminderTexts texts,
  }) async {}

  @override
  Stream<ReminderResponse> get responses => const Stream.empty();

  @override
  Future<ReminderResponse?> launchResponse() async => null;
}

const _channelId = 'reminders';
const _doneAction = 'done';

/// The notification channel's name and description, and the action label.
typedef ReminderTexts = ({String channelName, String channelDescription, String doneLabel});

/// Reminders through `flutter_local_notifications` on Android.
final class AndroidReminders implements Reminders {
  new();

  final _plugin = FlutterLocalNotificationsPlugin();
  final _responses = StreamController<ReminderResponse>.broadcast();
  late final Future<void> _ready = _init();

  Future<void> _init() async {
    tz_data.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } on Object catch (error) {
      // An unknown zone name falls back to UTC: reminders still fire, at
      // the wrong hour, which beats not firing at all.
      debugPrint('Time zone not found, reminders use UTC: $error');
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_notification'),
      ),
      onDidReceiveNotificationResponse: _onResponse,
      onDidReceiveBackgroundNotificationResponse: onReminderResponseInBackground,
    );
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  @override
  bool get supported => true;

  @override
  Future<bool> requestPermission() async {
    await _ready;
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<bool> permitted() async {
    await _ready;
    return await _android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> onTime() async {
    await _ready;
    return await _android?.canScheduleExactNotifications() ?? false;
  }

  @override
  Future<void> requestOnTime() async {
    await _ready;
    await _android?.requestExactAlarmsPermission();
  }

  @override
  Future<void> replaceAll(List<ScheduledReminder> reminders, {required ReminderTexts texts}) async {
    await _ready;
    await _plugin.cancelAllPendingNotifications();
    final mode = await onTime()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        texts.channelName,
        channelDescription: texts.channelDescription,
        category: AndroidNotificationCategory.reminder,
        actions: [AndroidNotificationAction(_doneAction, texts.doneLabel)],
      ),
    );
    for (final reminder in reminders) {
      final first = reminder.plan.firstAt;
      await _plugin.zonedSchedule(
        id: reminder.plan.id,
        title: reminder.title,
        body: reminder.body,
        payload: '${reminder.plan.habitId}',
        scheduledDate: tz.TZDateTime(
          tz.local,
          first.year,
          first.month,
          first.day,
          first.hour,
          first.minute,
        ),
        notificationDetails: details,
        // Inexact alarms need no special permission; a reminder a few
        // minutes late is fine for a habit.
        androidScheduleMode: mode,
        matchDateTimeComponents: switch (reminder.plan.repeat) {
          ReminderRepeat.daily => DateTimeComponents.time,
          ReminderRepeat.weekly => DateTimeComponents.dayOfWeekAndTime,
        },
      );
    }
  }

  void _onResponse(NotificationResponse response) {
    final habitId = int.tryParse(response.payload ?? '');
    if (habitId == null) return;
    _responses.add(
      response.actionId == _doneAction ? ReminderDone(habitId) : ReminderOpened(habitId),
    );
  }

  @override
  Stream<ReminderResponse> get responses => _responses.stream;

  @override
  Future<ReminderResponse?> launchResponse() async {
    await _ready;
    final details = await _plugin.getNotificationAppLaunchDetails();
    final response = details?.notificationResponse;
    final habitId = int.tryParse(response?.payload ?? '');
    if (details?.didNotificationLaunchApp != true || habitId == null) return null;
    return ReminderOpened(habitId);
  }
}

/// "Done" pressed while the app wasn't running. This runs in a background
/// isolate, which reaches the same database through drift's shared isolate.
@pragma('vm:entry-point')
Future<void> onReminderResponseInBackground(NotificationResponse response) async {
  final habitId = int.tryParse(response.payload ?? '');
  if (response.actionId != _doneAction || habitId == null) return;
  DartPluginRegistrant.ensureInitialized();
  final db = AppDatabase.open();
  try {
    await markDoneFromReminder(HabitStore(db), habitId, Day.of(DateTime.now()));
  } finally {
    await db.close();
  }
}

/// Marks [habitId] done on [day], keeping a higher amount already logged.
Future<void> markDoneFromReminder(HabitStore store, int habitId, Day day) async {
  final habit = await store.habit(habitId);
  if (habit == null) return;
  final current = await store.amountOn(habitId, day);
  await store.setAmount(habitId, day, doneAmount(habit, current));
}

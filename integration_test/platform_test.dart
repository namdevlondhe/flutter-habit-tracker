// Runs on a device or emulator, against the real Android host:
//
//   flutter test integration_test -d emulator-5554
import 'package:flutter_test/flutter_test.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/reminder_plan.dart';
import 'package:habits/platform/host_api.g.dart';
import 'package:habits/platform/host_bridge.dart';
import 'package:habits/platform/reminders.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the Kotlin host answers every Pigeon call', (tester) async {
    final bridge = AndroidHostBridge();
    await bridge.updateWidget(
      WidgetSnapshot(
        epochDay: Day.of(DateTime.now()).epochDay,
        title: 'Today',
        emptyText: 'Nothing due today',
        staleText: 'Open Habits to start the day',
        habits: [
          WidgetHabit(
            id: 1,
            emoji: '💧',
            name: 'Drink water',
            color: 0xFF1E88E5,
            amount: 3,
            target: 8,
            tap: WidgetTap.increment,
            progressText: '',
          ),
        ],
      ),
    );
    expect(await bridge.takePendingCheckIns(), isEmpty);
    await bridge.setKeepScreenOn(on: true);
    await bridge.setKeepScreenOn(on: false);
  });

  testWidgets('reminders schedule and clear through the notification plugin', (tester) async {
    final reminders = AndroidReminders();
    const texts = (
      channelName: 'Habit reminders',
      channelDescription: "A nudge at each habit's reminder time",
      doneLabel: 'Done',
    );
    expect(await reminders.permitted(), isA<bool>());
    final tomorrow = Day.of(DateTime.now()).plusDays(1);
    await reminders.replaceAll([
      ScheduledReminder(
        plan: ReminderPlan(
          id: 8,
          habitId: 1,
          first: tomorrow,
          time: const ClockTime(9, 0),
          repeat: ReminderRepeat.daily,
        ),
        title: '💧 Drink water',
        body: "Today's goal: 8 glasses",
      ),
    ], texts: texts);
    await reminders.replaceAll(const [], texts: texts);
  });
}

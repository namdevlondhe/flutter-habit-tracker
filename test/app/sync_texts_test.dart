import 'package:flutter_test/flutter_test.dart';
import 'package:habits/app/app_effects.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/habit_log.dart';
import 'package:habits/domain/sample_data.dart';
import 'package:habits/domain/settings.dart';
import 'package:habits/l10n/app_localizations.dart';
import 'package:habits/platform/host_api.g.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/harness.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final hi = lookupAppLocalizations(const Locale('hi'));
  final sample = SampleData.generate(testToday);
  final logs = [
    for (final habit in sample.habits)
      HabitLog(habit, [
        ...sample.checkIns.where((c) => c.habitId == habit.id),
      ], workouts: sample.workouts),
  ];

  test("the widget gets today's due habits, with taps that suit each kind", () {
    final snapshot = widgetSnapshot(en, logs, testToday, DateTime.monday);
    expect(snapshot.epochDay, testToday.epochDay);
    expect(snapshot.title, 'Today');
    final byName = {for (final h in snapshot.habits) h.name: h};
    expect(byName.keys, containsAll(['Drink water', 'Meditate', 'Journal']));
    expect(byName['Drink water']!.tap, WidgetTap.increment);
    expect(byName['Drink water']!.amount, 3);
    expect(byName['Meditate']!.tap, WidgetTap.toggle);
    expect(byName['Meditate']!.amount, 1);
    expect(byName['Read']!.tap, WidgetTap.open);
    expect(byName['Meditate']!.progressText, startsWith('🔥 '));
  });

  test('snapshots compare by value, so unchanged data is not sent twice', () {
    expect(
      widgetSnapshot(en, logs, testToday, DateTime.monday),
      widgetSnapshot(en, logs, testToday, DateTime.monday),
    );
    expect(
      widgetSnapshot(en, logs, testToday, DateTime.monday),
      isNot(widgetSnapshot(hi, logs, testToday, DateTime.monday)),
    );
  });

  test('reminder texts follow the habit kind and language', () {
    final water = Habit(
      id: 1,
      name: 'Drink water',
      emoji: '💧',
      color: 0xFF1E88E5,
      kind: HabitKind.count,
      target: 8,
      unit: 'glasses',
      schedule: const Daily(),
      reminder: const ClockTime(20, 0),
      startDay: testToday,
    );
    final read = water.copyWith(
      id: 2,
      name: 'Read',
      emoji: '📚',
      kind: HabitKind.minutes,
      target: 20,
    );
    final meditate = water.copyWith(id: 3, name: 'Meditate', kind: HabitKind.check, target: 1);
    final reminders = scheduledReminders(
      en,
      [HabitLog(water, const []), HabitLog(read, const []), HabitLog(meditate, const [])],
      testNow,
      const AppSettings(),
    );
    expect(
      [for (final r in reminders) (r.title, r.body)],
      [
        ('💧 Drink water', "Today's goal: 8 glasses"),
        ('📚 Read', "Today's goal: 20 min"),
        ('💧 Meditate', "Tap Done once it's done."),
      ],
    );
    expect(
      scheduledReminders(hi, [HabitLog(read, const [])], testNow, const AppSettings()).single.body,
      'आज का लक्ष्य: 20 मिनट',
    );
  });
}

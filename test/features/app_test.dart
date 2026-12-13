import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/harness.dart';

void main() {
  testWidgets('the tabs show their screens', (tester) async {
    final db = memoryDatabase();
    await tester.runAsync(() => loadSample(db));
    await pumpApp(tester, db);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Insights'));
    await settle(tester);
    expect(find.text('Last 26 weeks'), findsOneWidget);
    expect(find.text('Completion'), findsOneWidget);

    await tester.tap(find.text('Workouts').last);
    await settle(tester);
    expect(find.text('Minutes per week'), findsOneWidget);

    await tester.tap(find.text('Settings').last);
    await settle(tester);
    expect(find.text('Theme'), findsOneWidget);

    await tester.tap(find.text('Today').last);
    await settle(tester);
    expect(find.text('Drink water'), findsOneWidget);
    await closeApp(tester, db);
  });

  testWidgets('back on another tab returns to Today', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);
    await tester.tap(find.text('Settings'));
    await settle(tester);
    expect(find.text('Theme'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Start small'), findsOneWidget);
    await closeApp(tester, db);
  });

  testWidgets('wide screens get a navigation rail', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db, size: const Size(1100, 800));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await closeApp(tester, db);
  });

  testWidgets('the dark theme setting applies at once', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);
    await tester.tap(find.text('Settings'));
    await settle(tester);
    await tester.tap(find.text('Dark'));
    await settle(tester);
    final context = tester.element(find.text('Theme'));
    expect(Theme.of(context).brightness, Brightness.dark);
    await closeApp(tester, db);
  });

  testWidgets('blocked notifications are shown in Settings and can be allowed', (tester) async {
    final db = memoryDatabase();
    final reminders = FakeReminders();
    await pumpApp(tester, db, reminders: reminders);
    await tester.tap(find.text('Settings'));
    await settle(tester);
    expect(
      find.text('Notifications are blocked for this app. Allow them in Android settings.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Allow'));
    await settle(tester);
    expect(reminders.permissionRequests, 1);
    expect(find.textContaining('Notifications are blocked'), findsNothing);
    await closeApp(tester, db);
  });

  testWidgets('loading the sample data asks to show its reminders', (tester) async {
    final db = memoryDatabase();
    final reminders = FakeReminders();
    await pumpApp(tester, db, reminders: reminders);
    await tester.tap(find.text('Try with sample data'));
    await settle(tester);
    expect(reminders.permissionRequests, 1);
    await closeApp(tester, db);
  });

  testWidgets('the app speaks Hindi when the phone does', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('hi', 'IN')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final db = memoryDatabase();
    await pumpApp(tester, db);
    expect(find.text('छोटे से शुरू करें'), findsOneWidget);
    expect(find.text('आँकड़े'), findsOneWidget);
    await closeApp(tester, db);
  });
}

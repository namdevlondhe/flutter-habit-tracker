import 'package:flutter_test/flutter_test.dart';
import 'package:habits/data/habit_store.dart';
import 'package:habits/platform/host_api.g.dart';
import 'package:habits/platform/reminders.dart';

import '../helpers/harness.dart';

void main() {
  testWidgets('a first start offers sample data, which fills Today', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);
    expect(find.text('Start small'), findsOneWidget);

    await tester.tap(find.text('Try with sample data'));
    await settle(tester);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('Meditate'), findsOneWidget);
    expect(find.textContaining('3 / 8 glasses', findRichText: true), findsOneWidget);
    await closeApp(tester, db);
  });

  testWidgets('checking a habit off and undoing it', (tester) async {
    final db = memoryDatabase();
    final store = HabitStore(db);
    final meditate = sampleHabit('Meditate');
    Future<int?> amount() => tester.runAsync(() => store.amountOn(meditate.id, testToday));
    await tester.runAsync(() => loadSample(db));
    await pumpApp(tester, db);
    expect(find.textContaining('1 of 6 done', findRichText: true), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Mark Meditate not done'));
    await settle(tester);
    expect(await amount(), 0);
    expect(find.text('Meditate is not done'), findsOneWidget);
    expect(find.textContaining('0 of 6 done', findRichText: true), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(await amount(), 1);

    // Screen readers reach the button as its own node.
    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Mark Meditate not done')),
      isSemantics(isButton: true, isChecked: true, hasTapAction: true),
    );
    semantics.dispose();
    await closeApp(tester, db);
  });

  testWidgets('counting up with the plus button', (tester) async {
    final db = memoryDatabase();
    await tester.runAsync(() => loadSample(db));
    await pumpApp(tester, db);

    await tester.tap(find.byTooltip('Add one to Drink water'));
    await settle(tester);
    expect(find.textContaining('4 / 8 glasses', findRichText: true), findsOneWidget);
    await closeApp(tester, db);
  });

  testWidgets('the home-screen widget gets snapshots, and its taps are saved', (tester) async {
    final db = memoryDatabase();
    await tester.runAsync(() => loadSample(db));
    final bridge = FakeHostBridge();
    await pumpApp(tester, db, bridge: bridge);
    await tester.pump(const Duration(milliseconds: 400));

    final water = bridge.snapshots.last.habits.firstWhere((h) => h.name == 'Drink water');
    expect(water.amount, 3);

    bridge.tapWidget([PendingCheckIn(habitId: water.id, epochDay: testToday.epochDay, delta: 2)]);
    await settle(tester);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('5 / 8 glasses', findRichText: true), findsOneWidget);
    expect(bridge.snapshots.last.habits.firstWhere((h) => h.id == water.id).amount, 5);
    await closeApp(tester, db);
  });

  testWidgets('reminders are planned, and "Done" on one checks the habit in', (tester) async {
    final db = memoryDatabase();
    await tester.runAsync(() => loadSample(db));
    final reminders = FakeReminders();
    await pumpApp(tester, db, reminders: reminders);
    await tester.pump(const Duration(milliseconds: 400));

    expect(reminders.texts?.channelName, 'Habit reminders');
    final scheduled = reminders.scheduled!;
    expect(scheduled, isNotEmpty);
    final water = scheduled.firstWhere((r) => r.title.endsWith('Drink water'));

    reminders.respond(ReminderDone(water.plan.habitId));
    await settle(tester);
    expect(find.textContaining('8 / 8 glasses', findRichText: true), findsOneWidget);
    await closeApp(tester, db);
  });
}

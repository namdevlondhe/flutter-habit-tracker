import 'package:flutter_test/flutter_test.dart';
import 'package:habits/data/habit_store.dart';
import 'package:habits/domain/habit.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/harness.dart';

void main() {
  testWidgets('creating a habit, ticking it off and archiving it', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);

    await tester.tap(find.text('New habit'));
    await settle(tester);
    await tester.tap(find.text('Save').first);
    await settle(tester);
    expect(find.text('Give it a name'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), '  Stretch ');
    await tester.tap(find.text('Save').first);
    await settle(tester);

    final [habit] = (await tester.runAsync(() => HabitStore(db).watchHabits().first))!;
    expect(habit.name, 'Stretch');
    expect(habit.kind, HabitKind.check);
    expect(habit.schedule, const Daily());
    expect(habit.startDay, testToday);

    expect(find.text('Stretch'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Mark Stretch done'));
    await settle(tester);
    expect(find.text('All done'), findsOneWidget);

    await tester.tap(find.text('Stretch'));
    await settle(tester);
    expect(find.textContaining('Streak'), findsOneWidget);
    await tester.tap(find.byTooltip('More'));
    await settle(tester);
    await tester.tap(find.text('Archive'));
    await settle(tester);
    expect(find.text('Archived: it no longer appears on Today.'), findsOneWidget);

    await tester.pageBack();
    await settle(tester);
    expect(find.text('Stretch'), findsNothing);
    expect(find.text('Start small'), findsOneWidget);
    await closeApp(tester, db);
  });

  testWidgets('a count habit keeps its target and unit', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);

    await tester.tap(find.text('New habit'));
    await settle(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Push-ups');
    await tester.tap(find.text('Count'));
    await settle(tester);
    expect(find.text('8'), findsOneWidget);
    await tester.tap(find.byTooltip('More'));
    await tester.pump();
    expect(find.text('9'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Unit'), 'reps');
    await tester.tap(find.text('Save').first);
    await settle(tester);

    final [habit] = (await tester.runAsync(() => HabitStore(db).watchHabits().first))!;
    expect(habit.kind, HabitKind.count);
    expect(habit.target, 9);
    expect(habit.unit, 'reps');
    expect(find.textContaining('0 / 9 reps', findRichText: true), findsOneWidget);
    await closeApp(tester, db);
  });
}

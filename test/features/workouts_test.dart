import 'package:flutter_test/flutter_test.dart';
import 'package:habits/data/habit_store.dart';
import 'package:habits/domain/interval_timer.dart';
import 'package:habits/domain/workout.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/harness.dart';

void main() {
  testWidgets('a Tabata session runs to the end and is saved as a HIIT workout', (tester) async {
    final db = memoryDatabase();
    final bridge = FakeHostBridge();
    var clock = Duration.zero;
    await pumpApp(tester, db, bridge: bridge, monotonic: () => clock);

    Future<void> at(Duration time) async {
      clock = time;
      await tester.pump(const Duration(milliseconds: 16));
    }

    await tester.tap(find.text('Workouts'));
    await settle(tester);
    await tester.tap(find.text('Interval timer'));
    await settle(tester);
    expect(find.text('Total ${_clock(IntervalPlan.tabata.total)}'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(find.text('Warm up'), findsOneWidget);
    expect(bridge.keepScreenOn, [true]);

    await at(const Duration(seconds: 11));
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Round 1 of 8'), findsOneWidget);

    await at(const Duration(seconds: 31));
    expect(find.text('Rest'), findsOneWidget);

    await at(IntervalPlan.tabata.total + const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Save this workout?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await settle(tester);

    expect(bridge.keepScreenOn, [true, false]);
    expect(find.text('Workout saved'), findsOneWidget);
    final [workout] = (await tester.runAsync(() => HabitStore(db).watchWorkouts().first))!;
    expect(workout.type, WorkoutType.hiit);
    expect(workout.duration, IntervalPlan.tabata.total);
    expect(workout.rounds, 8);
    expect(workout.startedAt, testNow);
    await closeApp(tester, db);
  });
}

String _clock(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

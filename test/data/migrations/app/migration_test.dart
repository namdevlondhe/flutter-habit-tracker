// Started from the test that `dart run drift_dev make-migrations` generates;
// the files in generated/ are rewritten by that command.
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habits/data/database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  group('every upgrade gives the schema of a fresh install', () {
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      for (final toVersion in versions.skip(i + 1)) {
        test('from $fromVersion to $toVersion', () async {
          final schema = await verifier.schemaAt(fromVersion);
          final db = AppDatabase(schema.newConnection());
          await verifier.migrateAndValidate(db, toVersion);
          await db.close();
        });
      }
    }
  });

  test('version 2 keeps every habit, check-in and setting', () async {
    const habit = v1.HabitsData(
      id: 1,
      name: 'Read',
      emoji: '📚',
      color: 0xFFF4511E,
      kind: 'minutes',
      target: 20,
      schedule: 'days:1,3,5',
      reminderMinutes: 21 * 60 + 30,
      startDay: 20700,
      archived: 0,
      sortOrder: 0,
    );
    const checkIn = v1.CheckInsData(habitId: 1, day: 20701, amount: 25, skipped: 0);
    const settings = v1.SettingsData(
      id: 1,
      theme: 'dark',
      dynamicColor: 0,
      firstWeekday: DateTime.sunday,
      weightKg: 70,
      remindersOn: 1,
    );

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insert(oldDb.habits, habit)
          ..insert(oldDb.checkIns, checkIn)
          ..insert(oldDb.settings, settings);
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.habits).get(), [
          const v2.HabitsData(
            id: 1,
            name: 'Read',
            emoji: '📚',
            color: 0xFFF4511E,
            kind: 'minutes',
            target: 20,
            schedule: 'days:1,3,5',
            reminderMinutes: 21 * 60 + 30,
            startDay: 20700,
            archived: 0,
            sortOrder: 0,
            // Existing habits don't start counting workouts by surprise.
            linkWorkouts: 0,
          ),
        ]);
        expect(await newDb.select(newDb.checkIns).get(), [
          const v2.CheckInsData(habitId: 1, day: 20701, amount: 25, skipped: 0),
        ]);
        expect(await newDb.select(newDb.settings).get(), [
          const v2.SettingsData(
            id: 1,
            theme: 'dark',
            dynamicColor: 0,
            firstWeekday: DateTime.sunday,
            weightKg: 70,
            remindersOn: 1,
          ),
        ]);
        expect(await newDb.select(newDb.workouts).get(), isEmpty);
      },
    );
  });
}

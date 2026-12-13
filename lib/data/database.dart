import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:habits/data/converters.dart';
import 'package:habits/data/database.steps.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/settings.dart';
import 'package:habits/domain/workout.dart';

part 'database.g.dart';

@DataClassName('HabitRow')
class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get emoji => text()();
  IntColumn get color => integer()();
  TextColumn get kind => textEnum<HabitKind>()();
  IntColumn get target => integer().withDefault(const Constant(1))();
  TextColumn get unit => text().nullable()();
  TextColumn get schedule => text().map(const ScheduleConverter())();

  /// Minutes after midnight.
  IntColumn get reminderMinutes => integer().nullable()();
  IntColumn get startDay => integer().map(const DayConverter())();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Added in version 2.
  BoolColumn get linkWorkouts => boolean().withDefault(const Constant(false))();
}

/// One row per habit and day. A row with no amount that isn't skipped is
/// deleted rather than kept.
@DataClassName('CheckInRow')
@TableIndex(name: 'check_ins_by_day', columns: {#day})
class CheckIns extends Table {
  IntColumn get habitId => integer().references(Habits, #id, onDelete: KeyAction.cascade)();
  IntColumn get day => integer().map(const DayConverter())();
  IntColumn get amount => integer().withDefault(const Constant(0))();
  BoolColumn get skipped => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {habitId, day};
}

/// Finished workouts. Added in version 2.
@DataClassName('WorkoutRow')
@TableIndex(name: 'workouts_by_start', columns: {#startedAt})
class Workouts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => textEnum<WorkoutType>()();
  DateTimeColumn get startedAt => dateTime()();
  IntColumn get durationSeconds => integer()();
  IntColumn get rounds => integer().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();
}

/// A single row of preferences.
@DataClassName('SettingsRow')
class Settings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get theme =>
      textEnum<ThemePreference>().withDefault(Constant(ThemePreference.system.name))();
  BoolColumn get dynamicColor => boolean().withDefault(const Constant(true))();
  IntColumn get firstWeekday => integer().withDefault(const Constant(DateTime.monday))();
  RealColumn get weightKg => real().nullable()();
  BoolColumn get remindersOn => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Habits, CheckIns, Workouts, Settings])
final class AppDatabase extends _$AppDatabase {
  /// A database on [e]; tests pass an in-memory one.
  new(super.e);

  /// The app's database file, or IndexedDB/OPFS storage on the web.
  factory open() => AppDatabase(
    driftDatabase(
      name: 'habits',
      // A reminder's "Done" button writes from a background isolate.
      native: const DriftNativeOptions(shareAcrossIsolates: true),
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    ),
  );

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.createTable(schema.workouts);
        await m.create(schema.workoutsByStart);
        await m.addColumn(schema.habits, schema.habits.linkWorkouts);
      },
    ),
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

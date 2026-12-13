import 'package:drift/drift.dart';
import 'package:habits/data/database.dart';
import 'package:habits/domain/day.dart';
import 'package:habits/domain/habit.dart';
import 'package:habits/domain/settings.dart';
import 'package:habits/domain/workout.dart';

/// Reads and writes habits, check-ins, workouts and settings.
///
/// Every read is a stream: drift re-runs a query when a write touches its
/// tables, so screens update without being told.
final class HabitStore {
  new(this._db);

  final AppDatabase _db;

  Stream<List<Habit>> watchHabits() =>
      (_db.select(_db.habits)..orderBy([
            (h) => OrderingTerm(expression: h.sortOrder),
            (h) => OrderingTerm(expression: h.id),
          ]))
          .watch()
          .map((rows) => rows.map(_habit).toList());

  Stream<List<CheckIn>> watchCheckIns() =>
      _db.select(_db.checkIns).watch().map((rows) => rows.map(_checkIn).toList());

  /// Newest first.
  Stream<List<Workout>> watchWorkouts() =>
      (_db.select(_db.workouts)..orderBy([(w) => OrderingTerm.desc(w.startedAt)])).watch().map(
        (rows) => rows.map(_workout).toList(),
      );

  Stream<AppSettings> watchSettings() => _db
      .select(_db.settings)
      .watchSingleOrNull()
      .map((row) => row == null ? const AppSettings() : _settings(row));

  Future<Habit?> habit(int id) async {
    final row = await (_db.select(_db.habits)..where((h) => h.id.equals(id))).getSingleOrNull();
    return row == null ? null : _habit(row);
  }

  /// Inserts a new habit (id 0) at the end of the list, or updates an
  /// existing one. Returns the habit's id.
  Future<int> saveHabit(Habit habit) async {
    if (habit.id != 0) {
      await _db.update(_db.habits).replace(_habitRow(habit));
      return habit.id;
    }
    return await _db.transaction(() async {
      final last = _db.habits.sortOrder.max();
      final query = _db.selectOnly(_db.habits)..addColumns([last]);
      final next = (await query.map((row) => row.read(last)).getSingle() ?? -1) + 1;
      return await _db.into(_db.habits).insert(_habitRow(habit.copyWith(sortOrder: next)));
    });
  }

  /// Deletes the habit and, through the foreign key, its check-ins.
  Future<void> deleteHabit(int id) => (_db.delete(_db.habits)..where((h) => h.id.equals(id))).go();

  Future<void> setArchived(int id, {required bool archived}) => (_db.update(
    _db.habits,
  )..where((h) => h.id.equals(id))).write(HabitsCompanion(archived: Value(archived)));

  /// Puts the habits in the order of [ids].
  Future<void> reorder(List<int> ids) => _db.batch((batch) {
    for (final (index, id) in ids.indexed) {
      batch.update(
        _db.habits,
        HabitsCompanion(sortOrder: Value(index)),
        where: (h) => h.id.equals(id),
      );
    }
  });

  /// Sets the amount for a day. Logging progress ends a rest day; an amount
  /// of 0 removes the check-in.
  Future<void> setAmount(int habitId, Day day, int amount) async {
    if (amount <= 0) {
      await _where(habitId, day).go();
      return;
    }
    await _db
        .into(_db.checkIns)
        .insertOnConflictUpdate(
          CheckInsCompanion.insert(
            habitId: habitId,
            day: day,
            amount: Value(amount),
            skipped: const Value(false),
          ),
        );
  }

  /// The amount logged by hand for [habitId] on [day].
  Future<int> amountOn(int habitId, Day day) async {
    final row = await (_db.select(
      _db.checkIns,
    )..where((c) => c.habitId.equals(habitId) & c.day.equalsValue(day))).getSingleOrNull();
    return row?.amount ?? 0;
  }

  /// Adds [delta] to a day's amount in one transaction, so two quick taps (or
  /// a tap and a reminder's "Done" button) both count.
  Future<int> addAmount(int habitId, Day day, int delta) => _db.transaction(() async {
    final amount = (await amountOn(habitId, day) + delta).clamp(0, 1 << 30);
    await setAmount(habitId, day, amount);
    return amount;
  });

  /// Marks a day as a rest day, keeping any partial progress, or unmarks it.
  Future<void> setSkipped(int habitId, Day day, {required bool skipped}) async {
    if (skipped) {
      await _db
          .into(_db.checkIns)
          .insert(
            CheckInsCompanion.insert(habitId: habitId, day: day, skipped: const Value(true)),
            onConflict: DoUpdate((_) => const CheckInsCompanion(skipped: Value(true))),
          );
      return;
    }
    await _db.transaction(() async {
      await (_db.update(_db.checkIns)
            ..where((c) => c.habitId.equals(habitId) & c.day.equalsValue(day)))
          .write(const CheckInsCompanion(skipped: Value(false)));
      await (_where(habitId, day)..where((c) => c.amount.equals(0))).go();
    });
  }

  Future<int> saveWorkout(Workout workout) async {
    final row = WorkoutsCompanion(
      id: workout.id == 0 ? const Value.absent() : Value(workout.id),
      type: Value(workout.type),
      startedAt: Value(workout.startedAt),
      durationSeconds: Value(workout.duration.inSeconds),
      rounds: Value(workout.rounds),
      note: Value(workout.note),
    );
    return await _db.into(_db.workouts).insertOnConflictUpdate(row);
  }

  Future<void> deleteWorkout(int id) =>
      (_db.delete(_db.workouts)..where((w) => w.id.equals(id))).go();

  Future<void> saveSettings(AppSettings settings) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(
          id: const Value(1),
          theme: Value(settings.theme),
          dynamicColor: Value(settings.dynamicColor),
          firstWeekday: Value(settings.firstWeekday),
          weightKg: Value(settings.weightKg),
          remindersOn: Value(settings.remindersOn),
        ),
      );

  /// Replaces every habit, check-in and workout; settings are kept.
  Future<void> replaceAll({
    required List<Habit> habits,
    required List<CheckIn> checkIns,
    required List<Workout> workouts,
  }) => _db.transaction(() async {
    await _db.delete(_db.checkIns).go();
    await _db.delete(_db.habits).go();
    await _db.delete(_db.workouts).go();
    await _db.batch((batch) {
      batch
        ..insertAll(_db.habits, habits.map(_habitRow))
        ..insertAll(
          _db.checkIns,
          checkIns.map(
            (c) => CheckInsCompanion.insert(
              habitId: c.habitId,
              day: c.day,
              amount: Value(c.amount),
              skipped: Value(c.skipped),
            ),
          ),
        )
        ..insertAll(
          _db.workouts,
          workouts.map(
            (w) => WorkoutsCompanion.insert(
              type: w.type,
              startedAt: w.startedAt,
              durationSeconds: w.duration.inSeconds,
              rounds: Value(w.rounds),
              note: Value(w.note),
            ),
          ),
        );
    });
  });

  DeleteStatement<$CheckInsTable, CheckInRow> _where(int habitId, Day day) =>
      _db.delete(_db.checkIns)..where((c) => c.habitId.equals(habitId) & c.day.equalsValue(day));

  static Habit _habit(HabitRow row) => Habit(
    id: row.id,
    name: row.name,
    emoji: row.emoji,
    color: row.color,
    kind: row.kind,
    target: row.target,
    unit: row.unit,
    schedule: row.schedule,
    reminder: switch (row.reminderMinutes) {
      final minutes? => ClockTime.fromMinutes(minutes),
      null => null,
    },
    startDay: row.startDay,
    linkWorkouts: row.linkWorkouts,
    archived: row.archived,
    sortOrder: row.sortOrder,
  );

  static HabitsCompanion _habitRow(Habit habit) => HabitsCompanion(
    id: habit.id == 0 ? const Value.absent() : Value(habit.id),
    name: Value(habit.name),
    emoji: Value(habit.emoji),
    color: Value(habit.color),
    kind: Value(habit.kind),
    target: Value(habit.target),
    unit: Value(habit.unit),
    schedule: Value(habit.schedule),
    reminderMinutes: Value(habit.reminder?.inMinutes),
    startDay: Value(habit.startDay),
    archived: Value(habit.archived),
    sortOrder: Value(habit.sortOrder),
    linkWorkouts: Value(habit.linkWorkouts),
  );

  static CheckIn _checkIn(CheckInRow row) =>
      CheckIn(habitId: row.habitId, day: row.day, amount: row.amount, skipped: row.skipped);

  static Workout _workout(WorkoutRow row) => Workout(
    id: row.id,
    type: row.type,
    startedAt: row.startedAt,
    duration: Duration(seconds: row.durationSeconds),
    rounds: row.rounds,
    note: row.note,
  );

  static AppSettings _settings(SettingsRow row) => AppSettings(
    theme: row.theme,
    dynamicColor: row.dynamicColor,
    firstWeekday: row.firstWeekday,
    weightKg: row.weightKg,
    remindersOn: row.remindersOn,
  );
}

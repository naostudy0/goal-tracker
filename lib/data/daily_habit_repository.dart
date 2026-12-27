import 'package:drift/drift.dart';

import '../domain/calendar_day.dart';
import '../domain/daily_habit.dart';
import '../domain/daily_habit_repository.dart';
import '../domain/goal_library.dart';
import 'goal_database.dart';

class DriftDailyHabitRepository implements DailyHabitRepository {
  DriftDailyHabitRepository(this._database);

  final GoalDatabase _database;

  @override
  Future<List<SavedDailyHabit>> loadAll() => _database.transaction(() async {
    final habits = await (_database.select(
      _database.dailyHabits,
    )..orderBy([(table) => OrderingTerm.asc(table.id)])).get();
    if (habits.isEmpty) return [];

    final byHabit = <int, Map<DateTime, bool>>{};
    for (final row
        in await _database.select(_database.dailyHabitChecks).get()) {
      (byHabit[row.habitId] ??= {})[DateTime.parse('${row.day}T00:00:00Z')] =
          row.performed;
    }
    return [
      for (final row in habits)
        (id: row.id, habit: _toHabit(row, checks: byHabit[row.id] ?? const {})),
    ];
  });

  @override
  Future<void> create({
    required String name,
    required DateTime startsOn,
    required DateTime? endsOn,
  }) async {
    final habit = DailyHabit(name: name, startsOn: startsOn, endsOn: endsOn);
    await _database
        .into(_database.dailyHabits)
        .insert(
          DailyHabitsCompanion.insert(
            name: habit.name,
            startsOn: _dateText(habit.startsOn),
            endsOn: Value(
              habit.endsOn == null ? null : _dateText(habit.endsOn!),
            ),
          ),
        );
  }

  @override
  Future<void> saveCheck({
    required int habitId,
    required DateTime day,
    required DateTime today,
    required bool? performed,
  }) => _database.transaction(() async {
    await _database.requireOpenGoal(GoalKind.habit, habitId);
    final row = await (_database.select(
      _database.dailyHabits,
    )..where((table) => table.id.equals(habitId))).getSingleOrNull();
    if (row == null) throw StateError('Habit not found.');
    if (!_toHabit(row).canEdit(day, today)) {
      throw ArgumentError('The day is outside the habit correction period.');
    }
    final date = _dateText(day);
    if (performed == null) {
      await (_database.delete(_database.dailyHabitChecks)..where(
            (table) => table.habitId.equals(habitId) & table.day.equals(date),
          ))
          .go();
      return;
    }
    await _database
        .into(_database.dailyHabitChecks)
        .insertOnConflictUpdate(
          DailyHabitChecksCompanion.insert(
            habitId: habitId,
            day: date,
            performed: performed,
          ),
        );
  });

  DailyHabit _toHabit(
    StoredDailyHabit row, {
    Map<DateTime, bool> checks = const {},
  }) => DailyHabit(
    name: row.name,
    startsOn: DateTime.parse(row.startsOn),
    endsOn: row.endsOn == null ? null : DateTime.parse(row.endsOn!),
    checks: checks,
  );

  String _dateText(DateTime day) =>
      calendarDay(day).toIso8601String().split('T').first;
}

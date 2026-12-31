import 'package:drift/drift.dart';

import '../domain/calendar_day.dart';
import '../domain/latest_value_goal.dart';
import '../domain/latest_value_repository.dart';
import '../domain/goal_library.dart';
import 'goal_database.dart';

class DriftLatestValueRepository implements LatestValueRepository {
  DriftLatestValueRepository(this._database);
  final GoalDatabase _database;

  @override
  Future<List<SavedLatestValueGoal>> loadAll() =>
      _database.transaction(() async {
        final goals = await (_database.select(
          _database.latestValueGoals,
        )..orderBy([(table) => OrderingTerm.asc(table.id)])).get();
        if (goals.isEmpty) return [];
        final byGoal = <int, List<Measurement>>{};
        for (final row in await _ordered().get()) {
          (byGoal[row.goalId] ??= []).add(_measurement(row));
        }
        return [
          for (final row in goals)
            (id: row.id, goal: _goal(row, byGoal[row.id] ?? const [])),
        ];
      });

  @override
  Future<SavedLatestValueGoal> load(int goalId) =>
      _database.transaction(() async {
        final row = await _find(goalId);
        final entries =
            await (_ordered()..where((table) => table.goalId.equals(goalId)))
                .get();
        return (id: goalId, goal: _goal(row, entries.map(_measurement)));
      });

  @override
  Future<List<SavedMeasurement>> loadHistory(int goalId) async {
    final rows =
        await (_database.select(_database.measurements)
              ..where((table) => table.goalId.equals(goalId))
              ..orderBy([
                (table) => OrderingTerm.desc(table.day),
                (table) => OrderingTerm.desc(table.recordedAtMicros),
                (table) => OrderingTerm.desc(table.id),
              ]))
            .get();
    return [
      for (final row in rows) (id: row.id, measurement: _measurement(row)),
    ];
  }

  @override
  Future<int> create(LatestValueGoal goal) => _database.transaction(() async {
    final id = await _database
        .into(_database.latestValueGoals)
        .insert(
          LatestValueGoalsCompanion.insert(
            name: goal.name,
            unit: goal.unit,
            target: goal.target,
            atMost: goal.comparison == ValueComparison.atMost,
            startsOn: _date(goal.startsOn),
            endsOn: Value(goal.endsOn == null ? null : _date(goal.endsOn!)),
          ),
        );
    for (final entry in goal.measurements) {
      await _database
          .into(_database.measurements)
          .insert(
            MeasurementsCompanion.insert(
              goalId: id,
              day: _date(entry.day),
              recordedAtMicros: entry.recordedAt.microsecondsSinceEpoch,
              value: entry.value,
            ),
          );
    }
    return id;
  });

  @override
  Future<void> saveMeasurement({
    required int goalId,
    required DateTime day,
    required DateTime now,
    required int value,
    int? measurementId,
  }) => _database.transaction(() async {
    await _database.requireOpenGoal(GoalKind.latest, goalId);
    final goal = _goal(await _find(goalId));
    final entry = Measurement(day: day, recordedAt: now, value: value);
    if (!goal.includes(entry.day) || entry.day.isAfter(calendarDay(now))) {
      throw ArgumentError.value(day, 'day');
    }
    if (measurementId == null) {
      await _database
          .into(_database.measurements)
          .insert(
            MeasurementsCompanion.insert(
              goalId: goalId,
              day: _date(entry.day),
              recordedAtMicros: entry.recordedAt.microsecondsSinceEpoch,
              value: entry.value,
            ),
          );
    } else {
      final updated =
          await (_database.update(_database.measurements)..where(
                (table) =>
                    table.goalId.equals(goalId) &
                    table.id.equals(measurementId),
              ))
              .write(
                MeasurementsCompanion(
                  day: Value(_date(entry.day)),
                  value: Value(entry.value),
                ),
              );
      if (updated == 0) throw StateError('Measurement not found.');
    }
  });

  @override
  Future<void> deleteMeasurement({
    required int goalId,
    required int measurementId,
  }) => _database.transaction(() async {
    await _database.requireOpenGoal(GoalKind.latest, goalId);
    final deleted =
        await (_database.delete(_database.measurements)..where(
              (table) =>
                  table.goalId.equals(goalId) & table.id.equals(measurementId),
            ))
            .go();
    if (deleted == 0) throw StateError('Measurement not found.');
  });

  Future<StoredLatestValueGoal> _find(int id) async {
    final row = await (_database.select(
      _database.latestValueGoals,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
    if (row == null) throw StateError('Goal not found.');
    return row;
  }

  SimpleSelectStatement<$MeasurementsTable, StoredMeasurement> _ordered() =>
      _database.select(_database.measurements)
        ..orderBy([(table) => OrderingTerm.asc(table.id)]);

  LatestValueGoal _goal(
    StoredLatestValueGoal row, [
    Iterable<Measurement> entries = const [],
  ]) => LatestValueGoal(
    name: row.name,
    unit: row.unit,
    target: row.target,
    comparison: row.atMost ? ValueComparison.atMost : ValueComparison.atLeast,
    startsOn: DateTime.parse(row.startsOn),
    endsOn: row.endsOn == null ? null : DateTime.parse(row.endsOn!),
    measurements: entries,
  );

  Measurement _measurement(StoredMeasurement row) => Measurement(
    day: DateTime.parse(row.day),
    recordedAt: DateTime.fromMicrosecondsSinceEpoch(
      row.recordedAtMicros,
      isUtc: true,
    ),
    value: row.value,
  );

  String _date(DateTime day) => day.toIso8601String().split('T').first;
}

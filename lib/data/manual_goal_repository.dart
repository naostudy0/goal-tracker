import 'package:drift/drift.dart';

import '../domain/calendar_day.dart';
import '../domain/manual_goal.dart';
import '../domain/manual_goal_repository.dart';
import '../domain/goal_library.dart';
import 'goal_database.dart';

class DriftManualGoalRepository implements ManualGoalRepository {
  DriftManualGoalRepository(this._database);

  final GoalDatabase _database;

  @override
  Future<List<SavedManualGoal>> loadAll() => _database.transaction(() async {
    final goals = await (_database.select(
      _database.manualGoals,
    )..orderBy([(table) => OrderingTerm.asc(table.id)])).get();
    if (goals.isEmpty) return [];
    final byGoal = <int, List<ManualActivity>>{};
    for (final row in await _activities().get()) {
      (byGoal[row.goalId] ??= []).add(_activity(row));
    }
    return [
      for (final row in goals)
        (id: row.id, goal: _goal(row, byGoal[row.id] ?? const [])),
    ];
  });

  @override
  Future<SavedManualGoal> load(int goalId) => _database.transaction(() async {
    final row = await _findGoal(goalId);
    final entries =
        await (_activities()..where((table) => table.goalId.equals(goalId)))
            .get();
    return (id: goalId, goal: _goal(row, entries.map(_activity)));
  });

  @override
  Future<List<SavedManualActivity>> loadHistory(int goalId) async {
    final rows =
        await (_database.select(_database.manualActivities)
              ..where((table) => table.goalId.equals(goalId))
              ..orderBy([
                (table) => OrderingTerm.desc(table.day),
                (table) => OrderingTerm.desc(table.id),
              ]))
            .get();
    return [for (final row in rows) (id: row.id, activity: _activity(row))];
  }

  @override
  Future<int> create(ManualGoal goal) => _database.transaction(() async {
    final id = await _database
        .into(_database.manualGoals)
        .insert(
          ManualGoalsCompanion.insert(
            name: goal.name,
            startsOn: _dateText(goal.startsOn),
            endsOn: Value(_optionalDate(goal.endsOn)),
            achievedOn: Value(_optionalDate(goal.achievedOn)),
          ),
        );
    for (final activity in goal.activities) {
      await _database
          .into(_database.manualActivities)
          .insert(_activityValues(id, activity));
    }
    return id;
  });

  @override
  Future<void> saveActivity({
    required int goalId,
    required ManualActivity activity,
    required DateTime today,
    int? activityId,
  }) => _database.transaction(() async {
    await _database.requireOpenGoal(GoalKind.manual, goalId);
    _goal(await _findGoal(goalId)).recordActivity(activity, today: today);
    final values = _activityValues(goalId, activity);
    if (activityId == null) {
      await _database.into(_database.manualActivities).insert(values);
    } else {
      final updated =
          await (_database.update(_database.manualActivities)..where(
                (table) =>
                    table.goalId.equals(goalId) & table.id.equals(activityId),
              ))
              .write(values);
      if (updated == 0) throw StateError('Activity not found.');
    }
  });

  @override
  Future<void> deleteActivity({required int goalId, required int activityId}) =>
      _database.transaction(() async {
        await _database.requireOpenGoal(GoalKind.manual, goalId);
        final deleted =
            await (_database.delete(_database.manualActivities)..where(
                  (table) =>
                      table.goalId.equals(goalId) & table.id.equals(activityId),
                ))
                .go();
        if (deleted == 0) throw StateError('Activity not found.');
      });

  @override
  Future<void> setAchievement({
    required int goalId,
    required DateTime? day,
    required DateTime today,
  }) => _database.transaction(() async {
    await _database.requireOpenGoal(GoalKind.manual, goalId);
    final existing = _goal(await _findGoal(goalId));
    final changed = existing.withAchievement(day, today: today);
    if (identical(existing, changed)) return;
    await (_database.update(
      _database.manualGoals,
    )..where((table) => table.id.equals(goalId))).write(
      ManualGoalsCompanion(
        achievedOn: Value(_optionalDate(changed.achievedOn)),
      ),
    );
  });

  Future<StoredManualGoal> _findGoal(int goalId) async {
    final row = await (_database.select(
      _database.manualGoals,
    )..where((table) => table.id.equals(goalId))).getSingleOrNull();
    if (row == null) throw StateError('Goal not found.');
    return row;
  }

  SimpleSelectStatement<$ManualActivitiesTable, StoredManualActivity>
  _activities() =>
      _database.select(_database.manualActivities)
        ..orderBy([(table) => OrderingTerm.asc(table.id)]);

  ManualGoal _goal(
    StoredManualGoal row, [
    Iterable<ManualActivity> entries = const [],
  ]) => ManualGoal(
    name: row.name,
    startsOn: DateTime.parse(row.startsOn),
    endsOn: _readDate(row.endsOn),
    achievedOn: _readDate(row.achievedOn),
    activities: entries,
  );

  ManualActivity _activity(StoredManualActivity row) => ManualActivity(
    day: DateTime.parse(row.day),
    studyMinutes: row.studyMinutes,
    conversationMinutes: row.conversationMinutes,
    reflection: row.reflection,
  );

  ManualActivitiesCompanion _activityValues(
    int goalId,
    ManualActivity activity,
  ) => ManualActivitiesCompanion.insert(
    goalId: goalId,
    day: _dateText(activity.day),
    studyMinutes: Value(activity.studyMinutes),
    conversationMinutes: Value(activity.conversationMinutes),
    reflection: Value(activity.reflection),
  );

  String _dateText(DateTime day) =>
      calendarDay(day).toIso8601String().split('T').first;
  String? _optionalDate(DateTime? day) => day == null ? null : _dateText(day);
  DateTime? _readDate(String? day) => day == null ? null : DateTime.parse(day);
}

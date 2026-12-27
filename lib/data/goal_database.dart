import 'package:drift/drift.dart';

import '../domain/cumulative_goal.dart';
import '../domain/cumulative_goal_repository.dart';

part 'goal_database.g.dart';

@DataClassName('StoredGoal')
class Goals extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  IntColumn get target => integer()();
  TextColumn get startsOn => text()();
  TextColumn get endsOn => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('StoredContribution')
class Contributions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get goalId => integer().references(Goals, #id)();
  TextColumn get day => text()();
  IntColumn get count => integer()();
}

@DriftDatabase(tables: [Goals, Contributions])
class GoalDatabase extends _$GoalDatabase {
  GoalDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

class DriftCumulativeGoalRepository implements CumulativeGoalRepository {
  DriftCumulativeGoalRepository(this._database);

  final GoalDatabase _database;

  @override
  Future<List<SavedCumulativeGoal>> loadAll() =>
      _database.transaction(() async {
        final goals = await (_database.select(
          _database.goals,
        )..orderBy([(table) => OrderingTerm.asc(table.id)])).get();
        if (goals.isEmpty) return [];

        final entries = await (_database.select(
          _database.contributions,
        )..orderBy([(table) => OrderingTerm.asc(table.id)])).get();
        final byGoal = <int, List<Contribution>>{};
        for (final entry in entries) {
          (byGoal[entry.goalId] ??= []).add(_toContribution(entry));
        }
        return [
          for (final goal in goals)
            (id: goal.id, goal: _toDomain(goal, byGoal[goal.id] ?? const [])),
        ];
      });

  @override
  Future<int> create(CumulativeGoal goal) =>
      _database.transaction(() => _insertGoal(goal));

  @override
  Future<bool> restoreIntoEmpty(CumulativeGoal goal) =>
      _database.transaction(() async {
        final existing = await (_database.select(
          _database.goals,
        )..limit(1)).getSingleOrNull();
        if (existing != null) return false;
        await _insertGoal(goal);
        return true;
      });

  Future<int> _insertGoal(CumulativeGoal goal) async {
    // The existing INTEGER PRIMARY KEY already supports rowid allocation.
    final goalId = await _database
        .into(_database.goals)
        .insert(
          GoalsCompanion.insert(
            name: goal.name,
            target: goal.target,
            startsOn: _dateText(goal.startsOn),
            endsOn: Value(goal.endsOn == null ? null : _dateText(goal.endsOn!)),
          ),
        );
    for (final entry in goal.contributions) {
      await _insertContribution(goalId, entry);
    }
    return goalId;
  }

  @override
  Future<List<SavedContribution>> loadHistory(int goalId) async {
    final entries =
        await (_database.select(_database.contributions)
              ..where((table) => table.goalId.equals(goalId))
              ..orderBy([
                (table) => OrderingTerm.desc(table.day),
                (table) => OrderingTerm.desc(table.id),
              ]))
            .get();
    return [
      for (final entry in entries)
        (id: entry.id, contribution: _toContribution(entry)),
    ];
  }

  @override
  Future<void> saveContribution({
    required int goalId,
    required int count,
    required DateTime today,
    DateTime? day,
    int? contributionId,
  }) => _database.transaction(() async {
    final row = await (_database.select(
      _database.goals,
    )..where((table) => table.id.equals(goalId))).getSingleOrNull();
    if (row == null) throw StateError('A goal must be created first.');
    final entry = _toDomain(row)
        .newContribution(count: count, today: today, day: day);
    if (contributionId == null) {
      await _insertContribution(row.id, entry);
      return;
    }
    final updated =
        await (_database.update(_database.contributions)..where(
              (table) => _matchesContribution(table, goalId, contributionId),
            ))
            .write(
              ContributionsCompanion(
                day: Value(_dateText(entry.day)),
                count: Value(entry.count),
              ),
            );
    if (updated == 0) throw StateError('Contribution not found.');
  });

  @override
  Future<void> deleteContribution({
    required int goalId,
    required int contributionId,
  }) async {
    final deleted =
        await (_database.delete(_database.contributions)..where(
              (table) => _matchesContribution(table, goalId, contributionId),
            ))
            .go();
    if (deleted == 0) throw StateError('Contribution not found.');
  }

  Expression<bool> _matchesContribution(
    Contributions table,
    int goalId,
    int contributionId,
  ) => table.goalId.equals(goalId) & table.id.equals(contributionId);

  Contribution _toContribution(StoredContribution row) =>
      Contribution(day: DateTime.parse(row.day), count: row.count);

  CumulativeGoal _toDomain(
    StoredGoal row, [
    Iterable<Contribution> contributions = const [],
  ]) => CumulativeGoal(
    name: row.name,
    target: row.target,
    startsOn: DateTime.parse(row.startsOn),
    endsOn: row.endsOn == null ? null : DateTime.parse(row.endsOn!),
    contributions: contributions,
  );

  Future<void> _insertContribution(int goalId, Contribution entry) async {
    await _database
        .into(_database.contributions)
        .insert(
          ContributionsCompanion.insert(
            goalId: goalId,
            day: _dateText(entry.day),
            count: entry.count,
          ),
        );
  }

  String _dateText(DateTime date) => date.toIso8601String().split('T').first;
}

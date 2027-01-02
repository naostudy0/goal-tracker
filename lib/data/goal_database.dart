import 'package:drift/drift.dart';

import '../domain/cumulative_goal.dart';
import '../domain/cumulative_goal_repository.dart';
import '../domain/goal_library.dart';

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

@DataClassName('StoredGoalRevision')
class GoalRevisions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get goalId => integer().references(Goals, #id)();
  TextColumn get effectiveOn => text()();
  IntColumn get target => integer()();
  TextColumn get endsOn => text().nullable()();
}

@DataClassName('StoredDailyHabit')
class DailyHabits extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get startsOn => text()();
  TextColumn get endsOn => text().nullable()();
}

@DataClassName('StoredDailyHabitCheck')
class DailyHabitChecks extends Table {
  IntColumn get habitId => integer().references(DailyHabits, #id)();
  TextColumn get day => text()();
  BoolColumn get performed => boolean()();

  @override
  Set<Column> get primaryKey => {habitId, day};
}

@DataClassName('StoredManualGoal')
class ManualGoals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get startsOn => text()();
  TextColumn get endsOn => text().nullable()();
  TextColumn get achievedOn => text().nullable()();
}

@DataClassName('StoredManualActivity')
class ManualActivities extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get goalId => integer().references(ManualGoals, #id)();
  TextColumn get day => text()();
  IntColumn get studyMinutes => integer().nullable()();
  IntColumn get conversationMinutes => integer().nullable()();
  TextColumn get reflection => text().nullable()();
}

@DataClassName('StoredLatestValueGoal')
class LatestValueGoals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get unit => text()();
  IntColumn get target => integer()();
  BoolColumn get atMost => boolean()();
  TextColumn get startsOn => text()();
  TextColumn get endsOn => text().nullable()();
}

@DataClassName('StoredMeasurement')
class Measurements extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get goalId => integer().references(LatestValueGoals, #id)();
  TextColumn get day => text()();
  IntColumn get recordedAtMicros => integer()();
  IntColumn get value => integer()();
}

@DataClassName('StoredGoalProfile')
class GoalProfiles extends Table {
  TextColumn get kind => text()();
  IntColumn get goalId => integer()();
  TextColumn get description => text().nullable()();
  TextColumn get reason => text().nullable()();
  TextColumn get closedOn => text().nullable()();

  @override
  Set<Column> get primaryKey => {kind, goalId};
}

@DataClassName('StoredJournalField')
class JournalFields extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()();
  IntColumn get goalId => integer()();
  TextColumn get fieldKind => text()();
  TextColumn get label => text()();
  TextColumn get unit => text().nullable()();
  TextColumn get retiredOn => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {kind, goalId, id},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (kind, goal_id) REFERENCES goal_profiles (kind, goal_id) ON DELETE CASCADE',
  ];
}

@DataClassName('StoredJournalEntry')
class JournalEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()();
  IntColumn get goalId => integer()();
  TextColumn get day => text()();
  IntColumn get recordedAtMicros => integer()();
  IntColumn get updatedAtMicros => integer()();
  TextColumn get note => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {kind, goalId, id},
  ];

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (kind, goal_id) REFERENCES goal_profiles (kind, goal_id) ON DELETE CASCADE',
  ];
}

@DataClassName('StoredJournalValue')
class JournalValues extends Table {
  TextColumn get kind => text()();
  IntColumn get goalId => integer()();
  IntColumn get entryId => integer()();
  IntColumn get fieldId => integer()();
  IntColumn get amount => integer().nullable()();
  BoolColumn get checked => boolean().nullable()();
  TextColumn get body => text().nullable()();

  @override
  Set<Column> get primaryKey => {entryId, fieldId};

  @override
  List<String> get customConstraints => [
    'FOREIGN KEY (kind, goal_id, entry_id) REFERENCES journal_entries (kind, goal_id, id) ON DELETE CASCADE',
    'FOREIGN KEY (kind, goal_id, field_id) REFERENCES journal_fields (kind, goal_id, id) ON DELETE CASCADE',
    'CHECK ((amount IS NOT NULL) + (checked IS NOT NULL) + (body IS NOT NULL) = 1)',
  ];
}

@DriftDatabase(
  tables: [
    Goals,
    Contributions,
    GoalRevisions,
    DailyHabits,
    DailyHabitChecks,
    ManualGoals,
    ManualActivities,
    LatestValueGoals,
    Measurements,
    GoalProfiles,
    JournalFields,
    JournalEntries,
    JournalValues,
  ],
)
class GoalDatabase extends _$GoalDatabase {
  GoalDatabase(super.executor);

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) => transaction(() async {
      if (from < 2) await migrator.createTable(goalRevisions);
      if (from < 3) {
        await migrator.createTable(dailyHabits);
        await migrator.createTable(dailyHabitChecks);
      }
      if (from < 4) {
        await migrator.createTable(manualGoals);
        await migrator.createTable(manualActivities);
      }
      if (from < 5) {
        await migrator.createTable(latestValueGoals);
        await migrator.createTable(measurements);
      }
      if (from < 6) await migrator.createTable(goalProfiles);
      if (from < 7) {
        await migrator.createTable(journalFields);
        await migrator.createTable(journalEntries);
        await migrator.createTable(journalValues);
      }
    }),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  String goalTableName(GoalKind kind) => switch (kind) {
    GoalKind.cumulative => goals.actualTableName,
    GoalKind.habit => dailyHabits.actualTableName,
    GoalKind.manual => manualGoals.actualTableName,
    GoalKind.latest => latestValueGoals.actualTableName,
  };

  Future<void> requireOpenGoal(GoalKind kind, int id) async {
    final profile =
        await (select(goalProfiles)..where(
              (row) => row.kind.equals(kind.name) & row.goalId.equals(id),
            ))
            .getSingleOrNull();
    if (profile?.closedOn != null) throw StateError('The goal is closed.');
  }

  Future<bool> hasGoals() async {
    for (final table in <TableInfo<Table, DataClass>>[
      goals,
      dailyHabits,
      manualGoals,
      latestValueGoals,
    ]) {
      final query = selectOnly(table)
        ..addColumns([const Constant(1)])
        ..limit(1);
      if (await query.getSingleOrNull() != null) return true;
    }
    return false;
  }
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

        final entries = await _contributions().get();
        final byGoal = <int, List<Contribution>>{};
        for (final entry in entries) {
          (byGoal[entry.goalId] ??= []).add(_toContribution(entry));
        }
        final revisionsByGoal = <int, List<CumulativeRevision>>{};
        for (final row in await _revisions().get()) {
          (revisionsByGoal[row.goalId] ??= []).add(_toRevision(row));
        }
        return [
          for (final goal in goals)
            (
              id: goal.id,
              goal: _toDomain(
                goal,
                contributions: byGoal[goal.id] ?? const [],
                revisions: revisionsByGoal[goal.id],
              ),
            ),
        ];
      });

  @override
  Future<int> create(CumulativeGoal goal) =>
      _database.transaction(() => _insertGoal(goal));

  @override
  Future<bool> canRestoreIntoEmpty() =>
      _database.transaction(() async => !await _database.hasGoals());

  @override
  Future<bool> restoreIntoEmpty(CumulativeGoal goal) =>
      _database.transaction(() async {
        if (await _database.hasGoals()) return false;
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
            endsOn: Value(_nullableDateText(goal.endsOn)),
          ),
        );
    for (final entry in goal.contributions) {
      await _insertContribution(goalId, entry);
    }
    if (goal.revisions.length > 1) {
      for (final revision in goal.revisions) {
        await _insertRevision(goalId, revision);
      }
    }
    return goalId;
  }

  @override
  Future<void> revise({
    required int goalId,
    required int target,
    required DateTime? endsOn,
    required DateTime today,
  }) => _database.transaction(() async {
    await _database.requireOpenGoal(GoalKind.cumulative, goalId);
    final row = await (_database.select(
      _database.goals,
    )..where((table) => table.id.equals(goalId))).getSingleOrNull();
    if (row == null) throw StateError('Goal not found.');
    final records =
        await (_contributions()..where((table) => table.goalId.equals(goalId)))
            .get();
    final revisions =
        await (_revisions()..where((table) => table.goalId.equals(goalId)))
            .get();
    final current = _toDomain(
      row,
      contributions: records.map(_toContribution),
      revisions: revisions.isEmpty ? null : revisions.map(_toRevision),
    );
    final revised = current.revise(
      target: target,
      endsOn: endsOn,
      today: today,
    );
    if (identical(current, revised)) return;

    if (revisions.isEmpty) {
      await _insertRevision(goalId, current.revisions.first);
    }
    await _insertRevision(goalId, revised.revisions.last);
    await (_database.update(
      _database.goals,
    )..where((table) => table.id.equals(goalId))).write(
      GoalsCompanion(
        target: Value(revised.target),
        endsOn: Value(_nullableDateText(revised.endsOn)),
      ),
    );
  });

  @override
  Future<Map<DateTime, int>> loadDailyCounts(int goalId) async {
    final entries = await (_database.select(
      _database.contributions,
    )..where((table) => table.goalId.equals(goalId))).get();
    return dailyContributionCounts(entries.map(_toContribution));
  }

  @override
  Future<void> saveContribution({
    required int goalId,
    required int count,
    required DateTime today,
    DateTime? day,
    DateTime? previousDay,
  }) => _database.transaction(() async {
    await _database.requireOpenGoal(GoalKind.cumulative, goalId);
    final row = await (_database.select(
      _database.goals,
    )..where((table) => table.id.equals(goalId))).getSingleOrNull();
    if (row == null) throw StateError('A goal must be created first.');
    final source = calendarDay(previousDay ?? day ?? today);
    final previousCount = previousDay != null && count > CumulativeGoal.maxCount
        ? await _sumCounts(
            goalId,
            (table) => table.day.equals(_dateText(source)),
          )
        : null;
    final entry = _toDomain(row).newContribution(
      count: count,
      today: today,
      day: day,
      previousCount: previousCount,
    );
    if (source != entry.day) {
      final destination = _database.select(_database.contributions)
        ..where((table) => _onDay(table, goalId, entry.day))
        ..limit(1);
      if (await destination.getSingleOrNull() != null) {
        throw ArgumentError('The destination day already has a contribution.');
      }
    }
    final otherDays = await _sumCounts(
      goalId,
      (table) => table.day.equals(_dateText(source)).not(),
    );
    if (count > CumulativeGoal.maxTotalCount - otherDays) {
      throw ArgumentError('The total exceeds the integer storage range.');
    }
    final deleted = await _deleteDay(goalId, source);
    if (previousDay != null && deleted == 0) {
      throw StateError('Contribution not found.');
    }
    await _insertContribution(goalId, entry);
  });

  @override
  Future<void> deleteContribution({
    required int goalId,
    required DateTime day,
  }) => _database.transaction(() async {
    await _database.requireOpenGoal(GoalKind.cumulative, goalId);
    final deleted = await _deleteDay(goalId, calendarDay(day));
    if (deleted == 0) throw StateError('Contribution not found.');
  });

  Future<int> _sumCounts(
    int goalId,
    Expression<bool> Function(Contributions) filter,
  ) async {
    final table = _database.contributions;
    final sum = table.count.sum();
    final query = _database.selectOnly(table)
      ..addColumns([sum])
      ..where(table.goalId.equals(goalId) & filter(table));
    return (await query.getSingle()).read(sum) ?? 0;
  }

  Future<int> _deleteDay(int goalId, DateTime day) => (_database.delete(
    _database.contributions,
  )..where((table) => _onDay(table, goalId, day))).go();

  Expression<bool> _onDay(Contributions table, int goalId, DateTime day) =>
      table.goalId.equals(goalId) & table.day.equals(_dateText(day));

  CumulativeGoal _toDomain(
    StoredGoal row, {
    Iterable<Contribution> contributions = const [],
    Iterable<CumulativeRevision>? revisions,
  }) => CumulativeGoal(
    name: row.name,
    target: row.target,
    startsOn: DateTime.parse(row.startsOn),
    endsOn: row.endsOn == null ? null : DateTime.parse(row.endsOn!),
    contributions: contributions,
    revisions: revisions,
  );

  SimpleSelectStatement<$ContributionsTable, StoredContribution>
  _contributions() =>
      _database.select(_database.contributions)
        ..orderBy([(table) => OrderingTerm.asc(table.id)]);

  SimpleSelectStatement<$GoalRevisionsTable, StoredGoalRevision> _revisions() =>
      _database.select(_database.goalRevisions)
        ..orderBy([(table) => OrderingTerm.asc(table.id)]);

  Contribution _toContribution(StoredContribution row) =>
      Contribution(day: DateTime.parse(row.day), count: row.count);

  CumulativeRevision _toRevision(StoredGoalRevision row) => CumulativeRevision(
    effectiveOn: DateTime.parse(row.effectiveOn),
    target: row.target,
    endsOn: row.endsOn == null ? null : DateTime.parse(row.endsOn!),
  );

  Future<void> _insertRevision(int goalId, CumulativeRevision revision) async {
    await _database
        .into(_database.goalRevisions)
        .insert(
          GoalRevisionsCompanion.insert(
            goalId: goalId,
            effectiveOn: _dateText(revision.effectiveOn),
            target: revision.target,
            endsOn: Value(_nullableDateText(revision.endsOn)),
          ),
        );
  }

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

  String? _nullableDateText(DateTime? date) =>
      date == null ? null : _dateText(date);
}

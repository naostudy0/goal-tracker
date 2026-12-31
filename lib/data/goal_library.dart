import 'package:drift/drift.dart';

import '../domain/calendar_day.dart';
import '../domain/goal_library.dart';
import 'goal_database.dart';

class DriftGoalLibrary implements GoalLibrary {
  DriftGoalLibrary(this._database);
  final GoalDatabase _database;

  @override
  Future<List<GoalListEntry>> loadAll({GoalKind? kind}) =>
      _database.transaction(() async {
        final profileQuery = _database.select(_database.goalProfiles);
        if (kind != null) {
          profileQuery.where((row) => row.kind.equals(kind.name));
        }
        final profiles = {
          for (final row in await profileQuery.get())
            (kind: row.kind, id: row.goalId): row,
        };
        final items = <GoalListEntry>[];
        for (final selectedKind in kind == null ? GoalKind.values : [kind]) {
          final goalTable = _database.goalTableName(selectedKind);
          final (child, owner) = _records(selectedKind);
          final rows = await _database
              .customSelect(
                'SELECT g.id, g.name, g.starts_on, g.ends_on, '
                '(SELECT count(*) FROM $child r WHERE r.$owner = g.id) + '
                '(SELECT count(*) FROM journal_entries j WHERE j.kind = ? AND j.goal_id = g.id) '
                'AS record_count FROM $goalTable g',
                variables: [Variable(selectedKind.name)],
              )
              .get();
          for (final row in rows) {
            final id = row.read<int>('id');
            final details = profiles[(kind: selectedKind.name, id: id)];
            items.add(
              GoalListEntry(
                key: (kind: selectedKind, id: id),
                name: row.read<String>('name'),
                startsOn: _date(row.read<String>('starts_on'))!,
                endsOn: _date(row.readNullable<String>('ends_on')),
                closedOn: _date(details?.closedOn),
                description: details?.description,
                reason: details?.reason,
                recordCount: row.read<int>('record_count'),
              ),
            );
          }
        }
        items.sort(GoalListEntry.compareByStartDate);
        return items;
      });

  @override
  Future<void> edit(
    GoalKey key, {
    required String name,
    required String description,
    required String reason,
  }) => _database.transaction(() async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError.value(name, 'name');
    final row = await _requireGoal(key);
    final profile = await _profile(key);
    if (row.read<String>('name') != trimmed) {
      await _database.customStatement(
        'UPDATE ${_database.goalTableName(key.kind)} SET name = ? WHERE id = ?',
        [trimmed, key.id],
      );
    }
    await _database
        .into(_database.goalProfiles)
        .insertOnConflictUpdate(
          GoalProfilesCompanion.insert(
            kind: key.kind.name,
            goalId: key.id,
            description: Value(_optional(description)),
            reason: Value(_optional(reason)),
            closedOn: Value(profile?.closedOn),
          ),
        );
  });

  @override
  Future<void> close(GoalKey key, DateTime today) => _database.transaction(
    () async {
      final goal = await _requireGoal(key);
      final profile = await _profile(key);
      if (profile?.closedOn != null) return;
      final start = _date(goal.read<String>('starts_on'))!;
      final end = _date(goal.readNullable<String>('ends_on'));
      final day = calendarDay(today);
      final closed = end != null && end.isBefore(day) ? end : day;
      if (closed.isBefore(start)) {
        throw ArgumentError('The goal has not started.');
      }
      final cutoff = closed.toIso8601String().split('T').first;
      final (child, owner) = _records(key.kind);
      await _ensureNoFuture(child, owner, 'day', key.id, cutoff);
      final journal = await _database
          .customSelect(
            'SELECT 1 FROM journal_entries WHERE kind = ? AND goal_id = ? AND day > ? LIMIT 1',
            variables: [
              Variable(key.kind.name),
              Variable(key.id),
              Variable(cutoff),
            ],
          )
          .getSingleOrNull();
      if (journal != null) {
        throw ArgumentError('A journal entry is dated after the closing date.');
      }
      if (key.kind == GoalKind.cumulative) {
        await _ensureNoFuture(
          'goal_revisions',
          'goal_id',
          'effective_on',
          key.id,
          cutoff,
        );
      }
      if (key.kind == GoalKind.manual) {
        await _ensureNoFuture(
          'manual_goals',
          'id',
          'achieved_on',
          key.id,
          cutoff,
        );
      }
      await _database
          .into(_database.goalProfiles)
          .insertOnConflictUpdate(
            GoalProfilesCompanion.insert(
              kind: key.kind.name,
              goalId: key.id,
              description: Value(profile?.description),
              reason: Value(profile?.reason),
              closedOn: Value(cutoff),
            ),
          );
    },
  );

  @override
  Future<bool> delete(GoalKey key, {required int expectedRecordCount}) =>
      _database.transaction(() async {
        await _requireGoal(key);
        final (child, owner) = _records(key.kind);
        final count = await _database
            .customSelect(
              'SELECT (SELECT count(*) FROM $child WHERE $owner = ?) + '
              '(SELECT count(*) FROM journal_entries WHERE kind = ? AND goal_id = ?) AS total',
              variables: [
                Variable(key.id),
                Variable(key.kind.name),
                Variable(key.id),
              ],
            )
            .getSingle();
        if (count.read<int>('total') != expectedRecordCount) return false;
        await _database.customStatement('DELETE FROM $child WHERE $owner = ?', [
          key.id,
        ]);
        if (key.kind == GoalKind.cumulative) {
          await _database.customStatement(
            'DELETE FROM goal_revisions WHERE goal_id = ?',
            [key.id],
          );
        }
        await (_database.delete(_database.goalProfiles)..where(
              (row) =>
                  row.kind.equals(key.kind.name) & row.goalId.equals(key.id),
            ))
            .go();
        await _database.customStatement(
          'DELETE FROM ${_database.goalTableName(key.kind)} WHERE id = ?',
          [key.id],
        );
        return true;
      });

  Future<QueryRow> _requireGoal(GoalKey key) async {
    final row = await _database
        .customSelect(
          'SELECT name, starts_on, ends_on FROM ${_database.goalTableName(key.kind)} WHERE id = ?',
          variables: [Variable(key.id)],
        )
        .getSingleOrNull();
    if (row == null) throw StateError('Goal not found.');
    return row;
  }

  Future<StoredGoalProfile?> _profile(GoalKey key) =>
      (_database.select(_database.goalProfiles)..where(
            (row) => row.kind.equals(key.kind.name) & row.goalId.equals(key.id),
          ))
          .getSingleOrNull();

  Future<void> _ensureNoFuture(
    String table,
    String owner,
    String date,
    int id,
    String cutoff,
  ) async {
    final row = await _database
        .customSelect(
          'SELECT 1 FROM $table WHERE $owner = ? AND $date > ? LIMIT 1',
          variables: [Variable(id), Variable(cutoff)],
        )
        .getSingleOrNull();
    if (row != null) {
      throw ArgumentError('An entry is dated after the closing date.');
    }
  }

  (String, String) _records(GoalKind kind) => switch (kind) {
    GoalKind.cumulative => ('contributions', 'goal_id'),
    GoalKind.habit => ('daily_habit_checks', 'habit_id'),
    GoalKind.manual => ('manual_activities', 'goal_id'),
    GoalKind.latest => ('measurements', 'goal_id'),
  };

  DateTime? _date(String? date) =>
      date == null ? null : DateTime.parse('${date}T00:00:00Z');
  String? _optional(String text) => text.trim().isEmpty ? null : text.trim();
}

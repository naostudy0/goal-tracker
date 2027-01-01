import 'package:drift/drift.dart';

import '../domain/calendar_day.dart';
import '../domain/daily_habit.dart';
import '../domain/goal_journal.dart';
import '../domain/goal_library.dart';
import 'goal_database.dart';

class DriftGoalJournalRepository implements GoalJournalRepository {
  DriftGoalJournalRepository(this._db);
  final GoalDatabase _db;

  @override
  Future<Journal> load(GoalKey goal) => _db.transaction(() async {
    final fields = await _fields(goal);
    final records =
        await (_db.select(_db.journalEntries)
              ..where(
                (row) =>
                    row.kind.equals(goal.kind.name) &
                    row.goalId.equals(goal.id),
              )
              ..orderBy([
                (row) => OrderingTerm.desc(row.day),
                (row) => OrderingTerm.desc(row.recordedAtMicros),
                (row) => OrderingTerm.desc(row.id),
              ]))
            .get();
    final rows =
        await (_db.select(_db.journalValues)..where(
              (row) =>
                  row.kind.equals(goal.kind.name) & row.goalId.equals(goal.id),
            ))
            .get();
    final byEntry = <int, Map<int, JournalValue>>{};
    final byField = {for (final field in fields) field.id: field};
    for (final row in rows) {
      final value = _readValue(row);
      final field = byField[row.fieldId];
      if (field == null || !field.kind.accepts(value)) {
        throw const FormatException('Invalid journal field value.');
      }
      (byEntry[row.entryId] ??= {})[row.fieldId] = value;
    }
    return (
      fields: fields,
      entries: [
        for (final row in records)
          JournalEntry(
            id: row.id,
            day: _readDate(row.day),
            note: row.note,
            values: byEntry[row.id] ?? const {},
          ),
      ],
    );
  });

  @override
  Future<Map<GoalKey, List<JournalField>>> loadActiveFields() async {
    final rows =
        await (_db.select(_db.journalFields)
              ..where((row) => row.retiredOn.isNull())
              ..orderBy([(row) => OrderingTerm.asc(row.id)]))
            .get();
    final fields = <GoalKey, List<JournalField>>{};
    for (final row in rows) {
      final goal = (kind: GoalKind.values.byName(row.kind), id: row.goalId);
      (fields[goal] ??= []).add(_readField(row));
    }
    return fields;
  }

  @override
  Future<void> addField(
    GoalKey goal, {
    required String label,
    required JournalFieldKind kind,
    required String unit,
  }) => _db.transaction(() async {
    await _requireGoal(goal);
    await _db.requireOpenGoal(goal.kind, goal.id);
    final name = label.trim();
    final normalizedUnit = unit.trim();
    if (name.isEmpty ||
        (kind == JournalFieldKind.number && normalizedUnit.isEmpty)) {
      throw ArgumentError('A label and a numeric unit are required.');
    }
    await _ensureProfile(goal);
    await _db
        .into(_db.journalFields)
        .insert(
          JournalFieldsCompanion.insert(
            kind: goal.kind.name,
            goalId: goal.id,
            fieldKind: kind.name,
            label: name,
            unit: Value(
              kind == JournalFieldKind.number ? normalizedUnit : null,
            ),
          ),
        );
  });

  @override
  Future<void> retireField(GoalKey goal, int fieldId, DateTime today) =>
      _db.transaction(() async {
        await _db.requireOpenGoal(goal.kind, goal.id);
        final updated =
            await (_db.update(_db.journalFields)..where(
                  (row) =>
                      row.kind.equals(goal.kind.name) &
                      row.goalId.equals(goal.id) &
                      row.id.equals(fieldId) &
                      row.retiredOn.isNull(),
                ))
                .write(JournalFieldsCompanion(retiredOn: Value(_date(today))));
        if (updated == 0) throw StateError('Active field not found.');
      });

  @override
  Future<void> save(
    GoalKey goal, {
    required DateTime day,
    required DateTime now,
    required String note,
    required Map<int, JournalValue> values,
    int? entryId,
  }) => _db.transaction(() async {
    final scope = await _requireGoal(goal);
    await _db.requireOpenGoal(goal.kind, goal.id);
    _checkDay(goal, scope, day, now);
    final previous = entryId == null ? null : await _entry(goal, entryId);
    if (previous != null) _checkDay(goal, scope, _readDate(previous.day), now);

    final fields = {for (final field in await _fields(goal)) field.id: field};
    final updated = <int, JournalValue>{};
    for (final item in values.entries) {
      final field = fields[item.key];
      if (field == null ||
          field.retiredOn != null ||
          !field.kind.accepts(item.value)) {
        throw ArgumentError('Invalid or inactive field.');
      }
      final value = item.value;
      updated[item.key] = value is JournalText
          ? JournalText(value.text.trim())
          : value;
    }
    if (previous != null) {
      final stored = await (_db.select(
        _db.journalValues,
      )..where((row) => row.entryId.equals(previous.id))).get();
      for (final row in stored) {
        if (fields[row.fieldId]?.retiredOn != null) {
          updated[row.fieldId] = _readValue(row);
        }
      }
    }
    final memo = note.trim();
    if (updated.isEmpty && memo.isEmpty) {
      throw ArgumentError('A field value or note is required.');
    }

    final stamp = now.microsecondsSinceEpoch;
    final date = _date(day);
    for (final item in updated.entries.toList()) {
      final value = item.value;
      if (value is! JournalCheck) continue;
      final match = await _checkOn(goal, item.key, date);
      if (match == null || match == entryId) continue;
      if (entryId != null) {
        throw ArgumentError('A check already exists for that field and date.');
      }
      await _db
          .into(_db.journalValues)
          .insertOnConflictUpdate(_valueRow(goal, match, item.key, value));
      await (_db.update(_db.journalEntries)
            ..where((row) => row.id.equals(match)))
          .write(JournalEntriesCompanion(updatedAtMicros: Value(stamp)));
      updated.remove(item.key);
    }
    if (updated.isEmpty && memo.isEmpty) return;

    final id = previous?.id ?? await _insertEntry(goal, date, memo, stamp);
    if (previous != null) {
      await (_db.update(
        _db.journalEntries,
      )..where((row) => row.id.equals(id))).write(
        JournalEntriesCompanion(
          day: Value(date),
          note: Value(memo.isEmpty ? null : memo),
          updatedAtMicros: Value(stamp),
        ),
      );
      await (_db.delete(
        _db.journalValues,
      )..where((row) => row.entryId.equals(id))).go();
    }
    await _db.batch((batch) {
      batch.insertAll(_db.journalValues, [
        for (final item in updated.entries)
          _valueRow(goal, id, item.key, item.value),
      ]);
    });
  });

  @override
  Future<void> delete(GoalKey goal, int entryId, DateTime today) =>
      _db.transaction(() async {
        final scope = await _requireGoal(goal);
        await _db.requireOpenGoal(goal.kind, goal.id);
        final entry = await _entry(goal, entryId);
        _checkDay(goal, scope, _readDate(entry.day), today);
        await (_db.delete(
          _db.journalEntries,
        )..where((row) => row.id.equals(entryId))).go();
      });

  Future<int> _insertEntry(
    GoalKey goal,
    String date,
    String note,
    int stamp,
  ) async {
    await _ensureProfile(goal);
    return _db
        .into(_db.journalEntries)
        .insert(
          JournalEntriesCompanion.insert(
            kind: goal.kind.name,
            goalId: goal.id,
            day: date,
            recordedAtMicros: stamp,
            updatedAtMicros: stamp,
            note: Value(note.isEmpty ? null : note),
          ),
        );
  }

  Future<void> _ensureProfile(GoalKey goal) async {
    await _db
        .into(_db.goalProfiles)
        .insert(
          GoalProfilesCompanion.insert(kind: goal.kind.name, goalId: goal.id),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<QueryRow> _requireGoal(GoalKey goal) async {
    final table = _db.goalTableName(goal.kind);
    final row = await _db
        .customSelect(
          'SELECT starts_on, ends_on FROM $table WHERE id = ?',
          variables: [Variable(goal.id)],
        )
        .getSingleOrNull();
    if (row == null) throw StateError('Goal not found.');
    return row;
  }

  Future<StoredJournalEntry> _entry(GoalKey goal, int id) async {
    final row =
        await (_db.select(_db.journalEntries)..where(
              (row) =>
                  row.kind.equals(goal.kind.name) &
                  row.goalId.equals(goal.id) &
                  row.id.equals(id),
            ))
            .getSingleOrNull();
    if (row == null) throw StateError('Journal entry not found.');
    return row;
  }

  Future<int?> _checkOn(GoalKey goal, int fieldId, String date) async {
    final row = await _db
        .customSelect(
          'SELECT v.entry_id FROM journal_values v JOIN journal_entries e ON v.entry_id = e.id '
          'WHERE v.kind = ? AND v.goal_id = ? AND v.field_id = ? AND e.day = ?',
          variables: [
            Variable(goal.kind.name),
            Variable(goal.id),
            Variable(fieldId),
            Variable(date),
          ],
        )
        .getSingleOrNull();
    return row?.read<int>('entry_id');
  }

  Future<List<JournalField>> _fields(GoalKey goal) async {
    final rows =
        await (_db.select(_db.journalFields)
              ..where(
                (row) =>
                    row.kind.equals(goal.kind.name) &
                    row.goalId.equals(goal.id),
              )
              ..orderBy([(row) => OrderingTerm.asc(row.id)]))
            .get();
    return rows.map(_readField).toList();
  }

  JournalField _readField(StoredJournalField row) => JournalField(
    id: row.id,
    label: row.label,
    kind: JournalFieldKind.values.byName(row.fieldKind),
    unit: row.unit,
    retiredOn: row.retiredOn == null ? null : _readDate(row.retiredOn!),
  );

  JournalValue _readValue(StoredJournalValue row) {
    if (row.amount case final amount?) return JournalAmount(amount);
    if (row.checked case final checked?) return JournalCheck(checked);
    return JournalText(row.body!);
  }

  JournalValuesCompanion _valueRow(
    GoalKey goal,
    int id,
    int fieldId,
    JournalValue value,
  ) => JournalValuesCompanion.insert(
    kind: goal.kind.name,
    goalId: goal.id,
    entryId: id,
    fieldId: fieldId,
    amount: Value(value is JournalAmount ? value.amount : null),
    checked: Value(value is JournalCheck ? value.checked : null),
    body: Value(value is JournalText ? value.text : null),
  );

  void _checkDay(GoalKey goal, QueryRow row, DateTime date, DateTime now) {
    final day = calendarDay(date);
    final today = calendarDay(now);
    final end = row.readNullable<String>('ends_on');
    if (day.isBefore(_readDate(row.read<String>('starts_on'))) ||
        (end != null && day.isAfter(_readDate(end))) ||
        day.isAfter(today) ||
        (goal.kind == GoalKind.habit &&
            today.difference(day).inDays > DailyHabit.correctionDays)) {
      throw ArgumentError('Journal entry is outside the recordable period.');
    }
  }

  String _date(DateTime date) =>
      calendarDay(date).toIso8601String().split('T').first;
  DateTime _readDate(String date) => DateTime.parse('${date}T00:00:00Z');
}

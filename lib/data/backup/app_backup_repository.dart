import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show QueryExecutor, Variable;
import 'package:drift/native.dart';

import '../../domain/app_backup.dart';
import '../../domain/goal_journal.dart';
import '../../domain/goal_library.dart';
import '../daily_habit_repository.dart';
import '../goal_database.dart';
import '../goal_journal_repository.dart';
import '../goal_library.dart';
import '../latest_value_repository.dart';
import '../manual_goal_repository.dart';
import 'backup_json.dart';

const _format = 'goal-tracker-all';
const _version = 1;
const _sqliteConstraint = 19;

typedef _BackupRow = Map<String, Object?>;
typedef _BackupTables = Map<String, List<_BackupRow>>;

class DriftAppBackupRepository implements AppBackupRepository {
  DriftAppBackupRepository(
    this._db, {
    this._openValidationDatabase = NativeDatabase.new,
  });

  final GoalDatabase _db;
  final QueryExecutor Function(File) _openValidationDatabase;

  @override
  Future<void> export(DateTime now, BackupTextWriter write) =>
      _db.transaction(() async {
        final timestamp = jsonEncode(now.toUtc().toIso8601String());
        await write(
          '{"format":"$_format","formatVersion":$_version,'
          '"exportedAt":$timestamp,"tables":{',
        );
        var separator = '';
        for (final entry in _schema.entries) {
          await write('$separator"${entry.key}":');
          await writeBackupArray(
            _exportRows(entry.key, entry.value.keys),
            (row) => row,
            write,
          );
          separator = ',';
        }
        await write('}}');
      });

  Stream<_BackupRow> _exportRows(
    String table,
    Iterable<String> columns,
  ) async* {
    const pageSize = 256;
    final names = columns.join(', ');
    int? last;
    while (true) {
      final filter = last == null ? '' : 'WHERE rowid > ?';
      final rows = await _db
          .customSelect(
            'SELECT rowid AS backup_rowid, $names FROM $table $filter '
            'ORDER BY rowid LIMIT $pageSize',
            variables: [if (last != null) Variable(last)],
          )
          .get();
      for (final row in rows) {
        last = row.read<int>('backup_rowid');
        yield {for (final column in columns) column: row.data[column]};
      }
      if (rows.length < pageSize) return;
    }
  }

  @override
  Future<PreparedAppBackup> inspect(Stream<List<int>> contents) async {
    final data = _decode(await readBackupJson(contents));
    final directory = await Directory.systemTemp.createTemp(
      'goal-backup-stage-',
    );
    try {
      final staging = _BackupValidationDatabase(
        _openValidationDatabase(
          File.fromUri(directory.uri.resolve('validation.sqlite')),
        ),
      );
      try {
        await staging.transaction(() async {
          await _insert(staging, data);
          await _validate(staging, data);
        });
      } on ArgumentError {
        throw const FormatException('Backup contains inconsistent records.');
      } on SqliteException catch (error) {
        if (error.resultCode != _sqliteConstraint) rethrow;
        throw const FormatException('Backup contains inconsistent records.');
      } finally {
        await staging.close();
      }
    } finally {
      await directory.delete(recursive: true);
    }

    int count(String name) => data[name]!.length;
    return _PreparedBackup(data, (
      goals:
          count('goals') +
          count('daily_habits') +
          count('manual_goals') +
          count('latest_value_goals'),
      records:
          count('contributions') +
          count('daily_habit_checks') +
          count('manual_activities') +
          count('measurements') +
          count('journal_entries'),
    ));
  }

  @override
  Future<bool> canRestoreIntoEmpty() => _db.transaction(_isEmpty);

  @override
  Future<bool> restoreIntoEmpty(PreparedAppBackup backup) async {
    if (backup is! _PreparedBackup) {
      throw ArgumentError('Backup has not been validated.');
    }
    return _db.transaction(() async {
      if (!await _isEmpty()) return false;
      await _insert(_db, backup.tables);
      return true;
    });
  }

  Future<bool> _isEmpty() async {
    for (final name in _schema.keys) {
      final any = await _db
          .customSelect('SELECT 1 FROM $name LIMIT 1')
          .getSingleOrNull();
      if (any != null) return false;
    }
    return true;
  }

  static Future<void> _insert(GoalDatabase db, _BackupTables data) async {
    for (final entry in _schema.entries) {
      final keys = entry.value.keys;
      final columns = keys.join(', ');
      final binds = List.filled(keys.length, '?').join(', ');
      final statement = 'INSERT INTO ${entry.key} ($columns) VALUES ($binds)';
      for (final row in data[entry.key]!) {
        await db.customStatement(statement, [for (final key in keys) row[key]]);
      }
    }
  }
}

class _BackupValidationDatabase extends GoalDatabase {
  _BackupValidationDatabase(super.executor);
}

final class _PreparedBackup implements PreparedAppBackup {
  const _PreparedBackup(this.tables, this.counts);

  final _BackupTables tables;
  @override
  final BackupCounts counts;
}

_BackupTables _decode(Object? root) {
  if (root is! Map<String, Object?> ||
      root.length != 4 ||
      root['format'] != _format ||
      root['formatVersion'] is! int ||
      root['formatVersion'] != _version ||
      !_validExportTime(root['exportedAt'])) {
    throw const FormatException('Unsupported backup format.');
  }
  final tables = root['tables'];
  if (tables is! Map<String, Object?> || tables.length != _schema.length) {
    throw const FormatException('Invalid backup tables.');
  }

  final decoded = <String, List<_BackupRow>>{};
  for (final entry in _schema.entries) {
    final rows = tables[entry.key];
    if (rows is! List<Object?>) {
      throw const FormatException('Backup table is missing.');
    }
    final table = <_BackupRow>[];
    for (final row in rows) {
      if (row is! Map<String, Object?> || row.length != entry.value.length) {
        throw const FormatException('Invalid backup row.');
      }
      for (final column in entry.value.entries) {
        if (!row.containsKey(column.key) ||
            !column.value.accepts(row[column.key])) {
          throw const FormatException('Invalid backup field.');
        }
      }
      table.add(row);
    }
    decoded[entry.key] = List.unmodifiable(table);
  }
  return Map.unmodifiable(decoded);
}

bool _validExportTime(Object? value) {
  if (value is! String) return false;
  final parsed = DateTime.tryParse(value);
  return parsed != null && parsed.isUtc && parsed.toIso8601String() == value;
}

final _dayPattern = RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$');

bool _validDay(Object? value) {
  if (value is! String || !_dayPattern.hasMatch(value)) return false;
  final parsed = DateTime.tryParse('${value}T00:00:00Z');
  return parsed != null && parsed.toIso8601String().split('T').first == value;
}

enum _Column {
  id,
  integer,
  optionalInteger,
  text,
  optionalText,
  day,
  optionalDay,
  flag,
  optionalFlag,
  micros;

  bool accepts(Object? value) => switch (this) {
    id => value is int && value > 0,
    integer => value is int,
    optionalInteger => value == null || value is int,
    text => value is String && value.trim().isNotEmpty,
    optionalText => value == null || value is String,
    day => _validDay(value),
    optionalDay => value == null || _validDay(value),
    flag => value is int && (value == 0 || value == 1),
    optionalFlag => value == null || flag.accepts(value),
    micros =>
      value is int &&
          value >= -8640000000000000000 &&
          value <= 8640000000000000000,
  };
}

// The allowlist and parent-first insertion order are part of JSON format version 1.
const _schema = <String, Map<String, _Column>>{
  'goals': {
    'id': _Column.id,
    'name': _Column.text,
    'target': _Column.integer,
    'starts_on': _Column.day,
    'ends_on': _Column.optionalDay,
  },
  'contributions': {
    'id': _Column.id,
    'goal_id': _Column.id,
    'day': _Column.day,
    'count': _Column.integer,
  },
  'goal_revisions': {
    'id': _Column.id,
    'goal_id': _Column.id,
    'effective_on': _Column.day,
    'target': _Column.integer,
    'ends_on': _Column.optionalDay,
  },
  'daily_habits': {
    'id': _Column.id,
    'name': _Column.text,
    'starts_on': _Column.day,
    'ends_on': _Column.optionalDay,
  },
  'daily_habit_checks': {
    'habit_id': _Column.id,
    'day': _Column.day,
    'performed': _Column.flag,
  },
  'manual_goals': {
    'id': _Column.id,
    'name': _Column.text,
    'starts_on': _Column.day,
    'ends_on': _Column.optionalDay,
    'achieved_on': _Column.optionalDay,
  },
  'manual_activities': {
    'id': _Column.id,
    'goal_id': _Column.id,
    'day': _Column.day,
    'study_minutes': _Column.optionalInteger,
    'conversation_minutes': _Column.optionalInteger,
    'reflection': _Column.optionalText,
  },
  'latest_value_goals': {
    'id': _Column.id,
    'name': _Column.text,
    'unit': _Column.text,
    'target': _Column.integer,
    'at_most': _Column.flag,
    'starts_on': _Column.day,
    'ends_on': _Column.optionalDay,
  },
  'measurements': {
    'id': _Column.id,
    'goal_id': _Column.id,
    'day': _Column.day,
    'recorded_at_micros': _Column.micros,
    'value': _Column.integer,
  },
  'goal_profiles': {
    'kind': _Column.text,
    'goal_id': _Column.id,
    'description': _Column.optionalText,
    'reason': _Column.optionalText,
    'closed_on': _Column.optionalDay,
  },
  'journal_fields': {
    'id': _Column.id,
    'kind': _Column.text,
    'goal_id': _Column.id,
    'field_kind': _Column.text,
    'label': _Column.text,
    'unit': _Column.optionalText,
    'retired_on': _Column.optionalDay,
  },
  'journal_entries': {
    'id': _Column.id,
    'kind': _Column.text,
    'goal_id': _Column.id,
    'day': _Column.day,
    'recorded_at_micros': _Column.micros,
    'updated_at_micros': _Column.micros,
    'note': _Column.optionalText,
  },
  'journal_values': {
    'kind': _Column.text,
    'goal_id': _Column.id,
    'entry_id': _Column.id,
    'field_id': _Column.id,
    'amount': _Column.optionalInteger,
    'checked': _Column.optionalFlag,
    'body': _Column.optionalText,
  },
};

Future<void> _validate(GoalDatabase db, _BackupTables tables) async {
  // Reuse the application's constructors to check amounts, periods and revisions.
  await DriftCumulativeGoalRepository(db).loadAll();
  await DriftDailyHabitRepository(db).loadAll();
  await DriftManualGoalRepository(db).loadAll();
  await DriftLatestValueRepository(db).loadAll();

  final goals = {
    for (final item in await DriftGoalLibrary(db).loadAll()) item.key: item,
  };
  for (final row in tables['goal_profiles']!) {
    final goal = goals[_key(row)];
    if (goal == null) {
      throw const FormatException('Goal profile without a goal.');
    }
    final closed = goal.closedOn;
    final end = goal.endsOn;
    if (closed != null &&
        (closed.isBefore(goal.startsOn) ||
            (end != null && closed.isAfter(end)))) {
      throw const FormatException('Invalid closing date.');
    }
  }

  for (final (table, kind, owner, column) in [
    ('contributions', GoalKind.cumulative, 'goal_id', 'day'),
    ('goal_revisions', GoalKind.cumulative, 'goal_id', 'effective_on'),
    ('daily_habit_checks', GoalKind.habit, 'habit_id', 'day'),
    ('manual_activities', GoalKind.manual, 'goal_id', 'day'),
    ('manual_goals', GoalKind.manual, 'id', 'achieved_on'),
    ('measurements', GoalKind.latest, 'goal_id', 'day'),
  ]) {
    for (final row in tables[table]!) {
      final date = row[column] as String?;
      if (date != null) {
        _requireDay(goals[(kind: kind, id: row[owner]! as int)], date);
      }
    }
  }

  final journals = DriftGoalJournalRepository(db);
  final keys = <GoalKey>{
    for (final field in tables['journal_fields']!) _key(field),
    for (final record in tables['journal_entries']!) _key(record),
  };
  for (final key in keys) {
    final journal = await journals.load(key);
    final goal = goals[key];
    if (goal == null) throw const FormatException('Journal without a goal.');
    for (final field in journal.fields) {
      final unit = field.unit;
      if (field.kind == JournalFieldKind.number
          ? (unit?.trim().isEmpty ?? true)
          : unit != null) {
        throw const FormatException('Invalid journal unit.');
      }
    }
    final checks = <(DateTime, int)>{};
    for (final entry in journal.entries) {
      _requireDay(goal, entry.day.toIso8601String().split('T').first);
      if (entry.values.isEmpty && (entry.note?.trim().isEmpty ?? true)) {
        throw const FormatException('Empty journal entry.');
      }
      for (final value in entry.values.entries) {
        if (value.value is JournalCheck &&
            !checks.add((entry.day, value.key))) {
          throw const FormatException('Duplicate daily journal check.');
        }
      }
    }
  }
}

GoalKey _key(_BackupRow row) => (
  kind: GoalKind.values.byName(row['kind']! as String),
  id: row['goal_id']! as int,
);

void _requireDay(GoalListEntry? goal, String date) {
  if (goal == null) throw const FormatException('Record without a goal.');
  final day = DateTime.parse('${date}T00:00:00Z');
  final end = goal.lastDay;
  if (day.isBefore(goal.startsOn) || (end != null && day.isAfter(end))) {
    throw const FormatException('Record outside its goal period.');
  }
}

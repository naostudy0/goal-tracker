import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/data/backup/app_backup_repository.dart';
import 'package:goal_tracker/data/backup/cumulative_backup_codec.dart';
import 'package:goal_tracker/data/daily_habit_repository.dart';
import 'package:goal_tracker/data/goal_database.dart';
import 'package:goal_tracker/data/goal_journal_repository.dart';
import 'package:goal_tracker/data/goal_library.dart';
import 'package:goal_tracker/data/latest_value_repository.dart';
import 'package:goal_tracker/data/manual_goal_repository.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';
import 'package:goal_tracker/domain/goal_journal.dart';
import 'package:goal_tracker/domain/goal_library.dart';
import 'package:goal_tracker/domain/latest_value_goal.dart';
import 'package:goal_tracker/domain/manual_goal.dart';

final _first = DateTime.utc(2027, 1, 1);
final _next = DateTime.utc(2027, 1, 2);

void main() {
  test(
    'restores the Japanese annual goals used in the emulator preview',
    () async {
      final db = GoalDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final backup = DriftAppBackupRepository(db);
      final bytes = await File('test/fixtures/yearly-goals-preview.json')
          .readAsBytes();

      final prepared = await backup.inspect(_chunks(bytes));
      expect(prepared.counts, (goals: 4, records: 4));
      expect(await backup.restoreIntoEmpty(prepared), isTrue);

      final catalog = await DriftGoalLibrary(db).loadAll();
      expect(catalog.map((entry) => entry.name), [
        'スクワット合計10,000回',
        '英語で10分間会話できるようになる',
        'リンパマッサージ師の資格を取得する',
        '懸垂が1回できるようになる',
      ]);
      for (final goal in catalog) {
        expect(goal.startsOn, _first);
        expect(goal.endsOn, DateTime.utc(2027, 12, 31));
      }

      final cumulative = DriftCumulativeGoalRepository(db);
      expect((await cumulative.loadAll()).single.goal.target, 10000);
      expect(await cumulative.loadDailyCounts(catalog.first.key.id), {
        _first: 30,
      });

      final journal = DriftGoalJournalRepository(db);
      for (final goal in catalog.skip(1).take(2)) {
        final activity = (await DriftManualGoalRepository(db).load(goal.key.id))
            .goal;
        expect(activity.activities, isEmpty);
        final saved = await journal.load(goal.key);
        expect(saved.fields.single.label, '学習内容');
        expect(saved.entries.single.values.values.single, isA<JournalText>());
      }
      final pullUp = await journal.load(catalog.last.key);
      expect(pullUp.fields.map((field) => field.label), [
        '取り組み内容',
        '回数',
        '学んだこと',
      ]);
      expect(pullUp.fields[1].unit, '回');
      expect(
        pullUp.entries.single.values[pullUp.fields[1].id],
        isA<JournalAmount>(),
      );
    },
  );

  test(
    'round trips every table and keeps the closed goal and its records',
    () async {
      final bytes = await _sample();
      final db = GoalDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftAppBackupRepository(db);

      expect(await repo.canRestoreIntoEmpty(), isTrue);
      final prepared = await repo.inspect(_chunks(bytes));
      expect(prepared.counts, (goals: 4, records: 5));
      expect(await repo.canRestoreIntoEmpty(), isTrue);
      expect(await repo.restoreIntoEmpty(prepared), isTrue);
      expect(await _export(repo), bytes);
      expect(await repo.canRestoreIntoEmpty(), isFalse);

      final library = DriftGoalLibrary(db);
      final catalog = await library.loadAll();
      expect(catalog.map((entry) => entry.key.kind), GoalKind.values);
      final goal = catalog.first;
      expect(goal.description, '架空の説明');
      expect(goal.closedOn, _next);
      expect(goal.recordCount, 2);
      final journal = await DriftGoalJournalRepository(db).load(goal.key);
      expect(journal.fields.last.retiredOn, _next);
      expect(journal.entries.single.note, '架空のメモ');
      expect(journal.entries.single.values, hasLength(4));
    },
  );

  test('rejects damaged or different formats before saving any data', () async {
    final bytes = await _sample();
    final db = GoalDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftAppBackupRepository(db);

    for (final change in <void Function(Map<String, dynamic>)>[
      (root) => root['formatVersion'] = 2,
      (root) => root['formatVersion'] = 1.0,
      (root) => root['tables'].remove('journal_entries'),
      (root) => root['tables']['contributions'].first['goal_id'] = 404,
      (root) => root['tables']['contributions'].first['day'] = '2027-02-29',
      (root) => root['tables']['contributions'].first['day'] = '2027-01-03',
      (root) => root['tables']['goal_revisions'].removeLast(),
      (root) => root['tables']['measurements'].first['value'] = 1000000000,
      (root) => root['tables']['goal_profiles'].first['goal_id'] = 404,
      (root) => root['tables']['journal_values'].first['field_id'] = 404,
      (root) {
        final tables = root['tables'];
        final entry = Map<String, dynamic>.of(tables['journal_entries'].first);
        entry['id'] = 2;
        tables['journal_entries'].add(entry);
        final check = Map<String, dynamic>.of(tables['journal_values'].first);
        check['entry_id'] = 2;
        tables['journal_values'].add(check);
      },
    ]) {
      final root = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      change(root);
      await expectLater(
        repo.inspect(_chunks(utf8.encode(jsonEncode(root)))),
        throwsFormatException,
      );
    }
    await expectLater(repo.inspect(_chunks([0xff])), throwsFormatException);
    final legacy = const CumulativeBackupCodec().encode(
      CumulativeGoal(name: '架空の旧形式', target: 1, startsOn: _first),
    );
    await expectLater(repo.inspect(_chunks(legacy)), throwsFormatException);
    expect(await repo.canRestoreIntoEmpty(), isTrue);
  });

  test(
    'round trips a large all-data file across SQLite page boundaries',
    () async {
      final db = GoalDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = DriftAppBackupRepository(db);
      final note = List.filled(800, '架').join();
      await DriftManualGoalRepository(db).create(
        ManualGoal(
          name: '大容量の架空目標',
          startsOn: _first,
          activities: List.generate(
            513,
            (_) => ManualActivity(day: _first, reflection: note),
          ),
        ),
      );
      final bytes = await _export(repo);
      expect(bytes.length, greaterThan(1024 * 1024));
      final prepared = await repo.inspect(_chunks(bytes));
      expect(prepared.counts, (goals: 1, records: 513));
      await db.delete(db.manualActivities).go();
      await db.delete(db.manualGoals).go();
      expect(await repo.restoreIntoEmpty(prepared), isTrue);
      expect(await _export(repo), bytes);
    },
  );

  test('checks for existing goals again after confirmation', () async {
    final bytes = await _sample();
    final db = GoalDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftAppBackupRepository(db);
    final prepared = await repo.inspect(_chunks(bytes));
    final habits = DriftDailyHabitRepository(db);
    await habits.create(name: '架空の既存目標', startsOn: _first, endsOn: null);
    final before = await _export(repo);
    expect(await repo.restoreIntoEmpty(prepared), isFalse);
    expect(await _export(repo), before);
  });

  test('rolls back earlier rows when a later write fails', () async {
    final bytes = await _sample();
    final db = GoalDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftAppBackupRepository(db);
    final prepared = await repo.inspect(_chunks(bytes));
    await db.customStatement('''
      CREATE TRIGGER simulate_write_failure BEFORE INSERT ON journal_values
      BEGIN SELECT RAISE(ABORT, 'test fixture failure'); END
    ''');
    await expectLater(repo.restoreIntoEmpty(prepared), throwsException);
    expect(await repo.canRestoreIntoEmpty(), isTrue);
    await db.customStatement('DROP TRIGGER simulate_write_failure');
    expect(await repo.restoreIntoEmpty(prepared), isTrue);
    expect(await _export(repo), bytes);
  });
}

Future<Uint8List> _sample() async {
  final db = GoalDatabase(NativeDatabase.memory());
  try {
    final cumulative = DriftCumulativeGoalRepository(db);
    final goal = (
      kind: GoalKind.cumulative,
      id: await cumulative.create(
        CumulativeGoal(
          name: '架空の累積目標',
          target: 20,
          startsOn: _first,
          contributions: [Contribution(day: _first, count: 2)],
        ).revise(target: 30, endsOn: _next, today: _next),
      ),
    );

    final habits = DriftDailyHabitRepository(db);
    await habits.create(name: '架空の習慣', startsOn: _first, endsOn: null);
    await habits.saveCheck(
      habitId: (await habits.loadAll()).single.id,
      day: _first,
      today: _next,
      performed: false,
    );

    await DriftManualGoalRepository(db).create(
      ManualGoal(
        name: '架空の手動目標',
        startsOn: _first,
        achievedOn: _next,
        activities: [
          ManualActivity(day: _first, studyMinutes: 10, reflection: '架空の振り返り'),
        ],
      ),
    );

    await DriftLatestValueRepository(db).create(
      LatestValueGoal(
        name: '架空の最新値目標',
        unit: 'kg',
        target: 6500,
        comparison: ValueComparison.atMost,
        startsOn: _first,
        measurements: [
          Measurement(day: _first, recordedAt: _first, value: 6475),
        ],
      ),
    );

    final journal = DriftGoalJournalRepository(db);
    for (final kind in [
      JournalFieldKind.check,
      JournalFieldKind.number,
      JournalFieldKind.minutes,
      JournalFieldKind.text,
    ]) {
      await journal.addField(
        goal,
        label: '架空の${kind.label}',
        kind: kind,
        unit: kind == JournalFieldKind.number ? 'km' : '',
      );
    }
    final fields = (await journal.load(goal)).fields;
    await journal.save(
      goal,
      day: _first,
      now: _first,
      note: '架空のメモ',
      values: {
        fields[0].id: const JournalCheck(true),
        fields[1].id: const JournalAmount(-250),
        fields[2].id: const JournalAmount(10),
        fields[3].id: const JournalText('架空の文章'),
      },
    );
    await journal.retireField(goal, fields.last.id, _next);
    final library = DriftGoalLibrary(db);
    await library.edit(
      goal,
      name: '架空の更新済み目標',
      description: '架空の説明',
      reason: '架空の理由',
    );
    await library.close(goal, _next);
    return await _export(DriftAppBackupRepository(db));
  } finally {
    await db.close();
  }
}

Stream<List<int>> _chunks(List<int> bytes) async* {
  const chunkSize = 8192;
  for (var offset = 0; offset < bytes.length; offset += chunkSize) {
    yield bytes.skip(offset).take(chunkSize).toList();
  }
}

Future<Uint8List> _export(DriftAppBackupRepository repository) async {
  final buffer = StringBuffer();
  await repository.export(_next, (text) async {
    buffer.write(text);
  });
  return Uint8List.fromList(utf8.encode(buffer.toString()));
}

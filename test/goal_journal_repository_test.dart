import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/data/goal_database.dart';
import 'package:goal_tracker/data/goal_journal_repository.dart';
import 'package:goal_tracker/data/goal_library.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';
import 'package:goal_tracker/domain/goal_journal.dart';
import 'package:goal_tracker/domain/goal_library.dart';

import 'support/schema_fixture.dart';

void main() {
  final first = DateTime.utc(2027, 1, 1);
  final next = DateTime.utc(2027, 1, 2);

  test(
    'updates a same-day check while preserving its other values and note',
    () async {
      final db = GoalDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final cumulative = DriftCumulativeGoalRepository(db);
      final repo = DriftGoalJournalRepository(db);
      final id = await cumulative.create(
        CumulativeGoal(name: '架空の目標', target: 1, startsOn: first),
      );
      final goal = (kind: GoalKind.cumulative, id: id);
      await repo.addField(
        goal,
        label: '架空のチェック',
        kind: JournalFieldKind.check,
        unit: '',
      );
      await repo.addField(
        goal,
        label: '架空の計測値',
        kind: JournalFieldKind.number,
        unit: 'kg',
      );
      final fields = (await repo.load(goal)).fields;
      final check = fields.first.id;
      final amount = fields.last.id;

      await repo.save(
        goal,
        day: first,
        now: first,
        note: '架空メモ',
        values: {
          check: const JournalCheck(true),
          amount: const JournalAmount(0),
        },
      );
      await repo.save(
        goal,
        day: first,
        now: next,
        note: '',
        values: {check: const JournalCheck(false)},
      );
      final record = (await repo.load(goal)).entries.single;
      expect(record.note, '架空メモ');
      expect((record.values[check]! as JournalCheck).checked, isFalse);
      expect((record.values[amount]! as JournalAmount).amount, 0);

      await repo.save(
        goal,
        day: next,
        now: next,
        note: '',
        values: {check: const JournalCheck(true)},
      );
      final newer = (await repo.load(goal)).entries.first;
      await expectLater(
        repo.save(
          goal,
          entryId: newer.id,
          day: first,
          now: next,
          note: '',
          values: {check: const JournalCheck(true)},
        ),
        throwsArgumentError,
      );
      expect((await repo.load(goal)).entries.map((entry) => entry.day), [
        next,
        first,
      ]);

      await repo.retireField(goal, amount, next);
      await repo.save(
        goal,
        entryId: record.id,
        day: first,
        now: next,
        note: '更新済み',
        values: {},
      );
      final edited = (await repo.load(goal)).entries.last;
      expect((edited.values[amount]! as JournalAmount).amount, 0);
      expect(edited.values.containsKey(check), isFalse);
      await expectLater(
        repo.save(
          goal,
          day: next,
          now: next,
          note: '架空',
          values: {amount: const JournalAmount(100)},
        ),
        throwsArgumentError,
      );
    },
  );

  test(
    'upgrades version six and removes only entries emptied by editing',
    () async {
      final dir = await Directory.systemTemp.createTemp('journal-upgrade-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File.fromUri(dir.uri.resolve('fixture.sqlite'));
      final old = GoalDatabase(NativeDatabase(file));
      late final GoalKey goal;
      try {
        final cumulative = DriftCumulativeGoalRepository(old);
        final id = await cumulative.create(
          CumulativeGoal(name: '架空の目標', target: 10, startsOn: first),
        );
        goal = (kind: GoalKind.cumulative, id: id);
        await DriftGoalLibrary(old)
            .edit(goal, name: '架空の目標', description: '旧版の説明', reason: '');
        await setFixtureSchemaVersion(old, 6);
      } finally {
        await old.close();
      }

      final db = GoalDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final library = DriftGoalLibrary(db);
      expect((await library.loadAll()).single.description, '旧版の説明');
      final repo = DriftGoalJournalRepository(db);
      await repo.addField(
        goal,
        label: '確認',
        kind: JournalFieldKind.check,
        unit: '',
      );
      await repo.addField(
        goal,
        label: '時間',
        kind: JournalFieldKind.minutes,
        unit: '',
      );
      await repo.addField(
        goal,
        label: '補足',
        kind: JournalFieldKind.text,
        unit: '',
      );
      final [check, minutes, retired] = (await repo.load(goal)).fields
          .map((field) => field.id)
          .toList();
      final today = DateTime.utc(2027, 1, 6);

      for (var index = 0; index < 4; index++) {
        await repo.save(
          goal,
          day: first.add(Duration(days: index)),
          now: today,
          note: index == 1 ? '保持するメモ' : '',
          values: {
            check: const JournalCheck(true),
            if (index == 2) minutes: const JournalAmount(0),
            if (index == 3) retired: const JournalText('保存済みの値'),
          },
        );
      }
      await repo.retireField(goal, retired, today);
      for (final entry in (await repo.load(goal)).entries) {
        await repo.save(
          goal,
          entryId: entry.id,
          day: entry.day,
          now: today,
          note: entry.note ?? '',
          values: {
            if (entry.values.containsKey(minutes))
              minutes: entry.values[minutes]!,
          },
        );
      }

      final remaining = (await repo.load(goal)).entries;
      expect(remaining.map((entry) => entry.day.day), [4, 3, 2]);
      expect(remaining.first.values[retired], isA<JournalText>());
      expect((remaining[1].values[minutes] as JournalAmount).amount, 0);
      expect(remaining.last.note, '保持するメモ');
      expect(
        remaining.every((entry) => !entry.values.containsKey(check)),
        isTrue,
      );
      expect((await db.select(db.journalValues).get()), hasLength(2));
      expect((await library.loadAll()).single.recordCount, 3);
      await expectLater(
        repo.save(goal, day: today, now: today, note: '', values: {}),
        throwsArgumentError,
      );
    },
  );

  test(
    'rejects an unrelated field and includes journal entries in goal deletion',
    () async {
      final db = GoalDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final cumulative = DriftCumulativeGoalRepository(db);
      final repo = DriftGoalJournalRepository(db);
      final library = DriftGoalLibrary(db);
      final draft = CumulativeGoal(name: '架空の目標', target: 1, startsOn: first);
      final id = await cumulative.create(draft);
      final otherId = await cumulative.create(draft);
      final goal = (kind: GoalKind.cumulative, id: id);
      final other = (kind: GoalKind.cumulative, id: otherId);
      await repo.addField(
        goal,
        label: '架空の時間',
        kind: JournalFieldKind.minutes,
        unit: '',
      );
      final field = (await repo.load(goal)).fields.single;
      await expectLater(
        repo.save(
          other,
          day: first,
          now: next,
          note: '',
          values: {field.id: const JournalAmount(10)},
        ),
        throwsArgumentError,
      );
      await repo.save(
        goal,
        day: next,
        now: next,
        note: '',
        values: {field.id: const JournalAmount(10)},
      );
      expect(
        (await library.loadAll())
            .firstWhere((entry) => entry.key == goal)
            .recordCount,
        1,
      );
      await expectLater(library.close(goal, first), throwsArgumentError);
      expect(await library.delete(goal, expectedRecordCount: 0), isFalse);
      expect((await repo.load(goal)).entries, hasLength(1));
      expect(await library.delete(goal, expectedRecordCount: 1), isTrue);
      expect((await repo.load(goal)).entries, isEmpty);
      expect((await repo.load(goal)).fields, isEmpty);
      expect((await cumulative.loadAll()).single.id, otherId);
    },
  );
}

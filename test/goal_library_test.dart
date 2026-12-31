import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/data/goal_database.dart';
import 'package:goal_tracker/data/goal_library.dart';
import 'package:goal_tracker/data/manual_goal_repository.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';
import 'package:goal_tracker/domain/goal_library.dart';
import 'package:goal_tracker/domain/manual_goal.dart';

import 'support/schema_fixture.dart';

void main() {
  test(
    'adds goal profiles to version five without changing old goals',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'goal-library-test-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File.fromUri(directory.uri.resolve('fixture.sqlite'));
      final today = DateTime.utc(2027, 2, 1);
      final old = GoalDatabase(NativeDatabase(file));
      try {
        await DriftCumulativeGoalRepository(
          old,
        ).create(CumulativeGoal(name: '旧版の架空目標', target: 100, startsOn: today));
        await setFixtureSchemaVersion(old, 5);
      } finally {
        await old.close();
      }
      final db = GoalDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final library = DriftGoalLibrary(db);
      final entry = (await library.loadAll()).single;
      expect(entry.name, '旧版の架空目標');
      expect(entry.activeOn(today), isTrue);
      await library.edit(
        entry.key,
        name: entry.name,
        description: '架空の説明',
        reason: '',
      );
      expect((await library.loadAll()).single.description, '架空の説明');
    },
  );

  test(
    'counts and deletes only the matching goal and protects closed records',
    () async {
      final db = GoalDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final cumulative = DriftCumulativeGoalRepository(db);
      final manual = DriftManualGoalRepository(db);
      final library = DriftGoalLibrary(db);
      final start = DateTime.utc(2027, 12, 30);
      final nextYear = DateTime.utc(2028, 1, 1);
      final id = await cumulative.create(
        CumulativeGoal(name: '架空の回数', target: 100, startsOn: start),
      );
      final manualId = await manual.create(
        ManualGoal(name: '架空の資格', startsOn: start),
      );
      expect(id, manualId);
      final key = (kind: GoalKind.cumulative, id: id);
      await cumulative.saveContribution(goalId: id, count: 25, today: nextYear);
      await library.edit(
        key,
        name: '編集済み',
        description: '架空の説明',
        reason: '架空の理由',
      );
      final before = (await library.loadAll()).firstWhere(
        (entry) => entry.key == key,
      );
      expect(before.name, '編集済み');
      expect(before.description, '架空の説明');
      expect(before.recordCount, 1);
      expect(before.overlapsYear(2026), isFalse);
      expect(before.overlapsYear(2028), isTrue);
      await expectLater(library.close(key, start), throwsArgumentError);
      await library.close(key, nextYear);
      final closed = (await library.loadAll(kind: GoalKind.cumulative)).single;
      expect(closed.key, key);
      expect(closed.closedOn, nextYear);
      expect(closed.overlapsYear(2028), isTrue);
      expect(closed.overlapsYear(2029), isFalse);
      expect(closed.activeOn(nextYear), isFalse);
      await expectLater(
        cumulative.saveContribution(goalId: id, count: 10, today: nextYear),
        throwsStateError,
      );
      expect(await library.delete(key, expectedRecordCount: 0), isFalse);
      expect(await cumulative.loadDailyCounts(id), hasLength(1));
      expect(await library.delete(key, expectedRecordCount: 1), isTrue);
      expect(await cumulative.loadAll(), isEmpty);
      expect(await cumulative.loadDailyCounts(id), isEmpty);
      expect((await manual.loadAll()).single.goal.name, '架空の資格');
    },
  );
}

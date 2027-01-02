import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/data/backup/app_backup_repository.dart';
import 'package:goal_tracker/data/backup/cumulative_backup_codec.dart';
import 'package:goal_tracker/data/goal_database.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';

import 'support/schema_fixture.dart';

void main() {
  test('replaces the calendar day after an out-of-order save', () async {
    final database = GoalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftCumulativeGoalRepository(database);
    final older = DateTime.utc(2027, 1, 1);
    final newer = DateTime.utc(2027, 1, 2);
    final goalId = await repository.create(
      CumulativeGoal(name: 'テスト用の目標', target: 100, startsOn: older),
    );

    for (final (day, count) in [(newer, 20), (older, 10), (newer, 30)]) {
      await repository.saveContribution(
        goalId: goalId,
        count: count,
        today: newer,
        day: day,
      );
    }

    expect(await repository.loadDailyCounts(goalId), {older: 10, newer: 30});
    final saved = (await repository.loadAll()).single.goal;
    expect(saved.contributions, hasLength(2));
  });

  test(
    'replaces a day total atomically and preserves other days and goals',
    () async {
      final database = GoalDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = DriftCumulativeGoalRepository(database);
      final firstDay = DateTime.utc(2027, 1, 1);
      final lastDay = DateTime.utc(2027, 1, 2);
      final today = DateTime.utc(2027, 1, 3);
      final goalId = await repository.create(
        CumulativeGoal(
          name: '旧版の架空目標',
          target: 100,
          startsOn: firstDay,
          endsOn: lastDay,
          contributions: [
            Contribution(day: firstDay, count: 20),
            Contribution(day: firstDay, count: 5),
            Contribution(day: lastDay, count: 7),
          ],
        ),
      );
      final otherId = await repository.create(
        CumulativeGoal(
          name: '別の架空目標',
          target: 100,
          startsOn: firstDay,
          contributions: [Contribution(day: firstDay, count: 9)],
        ),
      );
      expect(await repository.loadDailyCounts(goalId), {
        firstDay: 25,
        lastDay: 7,
      });
      await expectLater(
        repository.saveContribution(goalId: goalId, count: 98, today: today),
        throwsArgumentError,
      );

      await database.customStatement("""
      CREATE TRIGGER simulate_write_failure BEFORE INSERT ON contributions
      BEGIN SELECT RAISE(ABORT, 'test fixture failure'); END
    """);
      await expectLater(
        repository.saveContribution(
          goalId: goalId,
          count: 10,
          today: today,
          day: firstDay,
        ),
        throwsException,
      );
      expect(await repository.loadDailyCounts(goalId), {
        firstDay: 25,
        lastDay: 7,
      });
      await database.customStatement('DROP TRIGGER simulate_write_failure');

      await repository.saveContribution(
        goalId: goalId,
        count: 10,
        today: today,
        day: firstDay,
      );
      await repository.saveContribution(
        goalId: goalId,
        count: 0,
        today: today,
        day: firstDay,
      );
      final saved = (await repository.loadAll()).first.goal;
      expect(saved.contributions, hasLength(2));
      expect(await repository.loadDailyCounts(goalId), {
        firstDay: 0,
        lastDay: 7,
      });
      expect(saved.progressOn(today)!.remaining, 93);

      await expectLater(
        repository.saveContribution(
          goalId: goalId,
          count: 2,
          today: today,
          day: lastDay,
          previousDay: firstDay,
        ),
        throwsArgumentError,
      );
      expect(await repository.loadDailyCounts(goalId), {
        firstDay: 0,
        lastDay: 7,
      });
      await repository.deleteContribution(goalId: goalId, day: firstDay);
      expect(await repository.loadDailyCounts(goalId), {lastDay: 7});
      await repository.saveContribution(
        goalId: goalId,
        count: 7,
        today: today,
        day: firstDay,
        previousDay: lastDay,
      );
      expect(await repository.loadDailyCounts(goalId), {firstDay: 7});
      expect(await repository.loadDailyCounts(otherId), {firstDay: 9});
    },
  );

  test('keeps a legacy daily total through edits, moves and backups', () async {
    final database = GoalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftCumulativeGoalRepository(database);
    final first = DateTime.utc(2027, 1, 1);
    final second = DateTime.utc(2027, 1, 2);
    final third = DateTime.utc(2027, 1, 3);
    const total = 1200000000;
    final goalId = await repository.create(
      CumulativeGoal(
        name: '旧版の架空目標',
        target: 100,
        startsOn: first,
        contributions: [
          Contribution(day: first, count: 600000000),
          Contribution(day: first, count: 600000000),
        ],
      ),
    );

    await expectLater(
      repository.saveContribution(goalId: goalId, count: total, today: third),
      throwsArgumentError,
    );
    await expectLater(
      repository.saveContribution(
        goalId: goalId,
        count: total + 1,
        today: third,
        day: first,
        previousDay: first,
      ),
      throwsArgumentError,
    );
    expect(await repository.loadDailyCounts(goalId), {first: total});

    for (final (source, destination) in [(first, first), (first, second)]) {
      await repository.saveContribution(
        goalId: goalId,
        count: total,
        today: third,
        day: destination,
        previousDay: source,
      );
      expect(await repository.loadDailyCounts(goalId), {destination: total});
      expect(
        (await repository.loadAll()).single.goal.contributions,
        hasLength(1),
      );
    }

    final saved = (await repository.loadAll()).single.goal;
    final singleDatabase = GoalDatabase(NativeDatabase.memory());
    addTearDown(singleDatabase.close);
    final singleRepository = DriftCumulativeGoalRepository(singleDatabase);
    const codec = CumulativeBackupCodec();
    expect(
      await singleRepository.restoreIntoEmpty(
        codec.decode(codec.encode(saved)),
      ),
      isTrue,
    );
    expect(await singleRepository.loadDailyCounts(1), {second: total});

    final allDatabase = GoalDatabase(NativeDatabase.memory());
    addTearDown(allDatabase.close);
    final allBackup = DriftAppBackupRepository(allDatabase);
    final buffer = StringBuffer();
    await DriftAppBackupRepository(database).export(third, (text) async {
      buffer.write(text);
    });
    final bytes = Stream.value(utf8.encode(buffer.toString()));
    expect(
      await allBackup.restoreIntoEmpty(await allBackup.inspect(bytes)),
      isTrue,
    );
    expect(
      await DriftCumulativeGoalRepository(allDatabase).loadDailyCounts(goalId),
      {second: total},
    );
  });

  test('rejects counts that would overflow a cumulative total', () async {
    final database = GoalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftCumulativeGoalRepository(database);
    final first = DateTime.utc(2027, 1, 1);
    final second = DateTime.utc(2027, 1, 2);
    const limit = CumulativeGoal.maxTotalCount;
    final goal = CumulativeGoal(
      name: '集計範囲確認用の目標',
      target: 100,
      startsOn: first,
      contributions: [Contribution(day: first, count: limit)],
    );
    final goalId = await repository.create(goal);

    await expectLater(
      repository.saveContribution(goalId: goalId, count: 1, today: second),
      throwsArgumentError,
    );
    expect(await repository.loadDailyCounts(goalId), {first: limit});

    const codec = CumulativeBackupCodec();
    final json = utf8
        .decode(codec.encode(goal))
        .replaceFirst(
          '"count":$limit}',
          '"count":$limit},{"day":"2027-01-02","count":1}',
        );
    expect(
      () => codec.decode(Uint8List.fromList(utf8.encode(json))),
      throwsFormatException,
    );
  });

  test(
    'restores a backup into an empty database without replacing a goal',
    () async {
      final database = GoalDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = DriftCumulativeGoalRepository(database);
      const codec = CumulativeBackupCodec();
      final day = DateTime.utc(2027, 1, 1);
      final archived = CumulativeGoal(
        name: '復元用の目標',
        target: 100,
        startsOn: day,
        contributions: [Contribution(day: day, count: 25)],
      ).revise(target: 150, endsOn: null, today: day);

      final other = CumulativeGoal(
        name: '別の目標',
        target: 80,
        startsOn: day,
        contributions: [Contribution(day: day, count: 60)],
      );
      final outcomes = await Future.wait([
        repository.restoreIntoEmpty(codec.decode(codec.encode(archived))),
        repository.restoreIntoEmpty(other),
      ]);
      expect(outcomes, [true, false]);

      final restored = (await repository.loadAll()).single.goal;
      expect(restored.name, archived.name);
      expect(restored.contributions.single.count, 25);
      expect(restored.revisions.map((version) => version.target), [100, 150]);
      expect(restored.progressOn(day)!.remaining, 125);
      expect(codec.encode(restored), codec.encode(archived));
    },
  );

  test('keeps existing version-one data and records for each goal', () async {
    final directory = await Directory.systemTemp.createTemp(
      'goal-tracker-test-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File.fromUri(directory.uri.resolve('test.sqlite'));
    final start = DateTime(2027, 1, 1);
    final first = GoalDatabase(NativeDatabase(file));
    try {
      // The original app always inserted its single goal with ID 1.
      await first
          .into(first.goals)
          .insert(
            GoalsCompanion.insert(
              id: const Value(1),
              name: 'テスト用の目標',
              target: 100,
              startsOn: '2027-01-01',
              endsOn: const Value('2027-01-10'),
            ),
          );
      await first
          .into(first.contributions)
          .insert(
            ContributionsCompanion.insert(
              goalId: 1,
              day: '2027-01-01',
              count: 25,
            ),
          );
      await setFixtureSchemaVersion(first, 1);
    } finally {
      await first.close();
    }

    final reopened = GoalDatabase(NativeDatabase(file));
    addTearDown(reopened.close);
    final repository = DriftCumulativeGoalRepository(reopened);
    final existing = (await repository.loadAll()).single;
    expect(existing.id, 1);
    final secondId = await repository.create(
      CumulativeGoal(name: 'もう一つの目標', target: 40, startsOn: start),
    );
    expect(secondId, isNot(existing.id));
    await repository.saveContribution(
      goalId: secondId,
      count: 10,
      today: start,
    );
    await expectLater(
      repository.saveContribution(
        goalId: existing.id,
        count: 50,
        today: DateTime(2027, 1, 11),
      ),
      throwsArgumentError,
    );
    await expectLater(
      repository.saveContribution(goalId: -1, count: 1, today: start),
      throwsStateError,
    );
    final goals = await repository.loadAll();
    final saved = goals.first.goal;
    expect(saved.name, 'テスト用の目標');
    expect(saved.endsOn, DateTime.utc(2027, 1, 10));
    expect(saved.contributions.single.day, DateTime.utc(2027, 1, 1));
    expect(saved.progressOn(start)!.remaining, 75);
    expect(saved.revisions.single.target, 100);
    expect(goals.last.goal.progressOn(start)!.remaining, 30);

    final changeDay = DateTime(2027, 1, 4);
    await repository.revise(
      goalId: existing.id,
      target: 150,
      endsOn: null,
      today: changeDay,
    );
    await repository.revise(
      goalId: existing.id,
      target: 120,
      endsOn: DateTime(2027, 1, 20),
      today: changeDay,
    );
    await expectLater(
      repository.revise(
        goalId: existing.id,
        target: 90,
        endsOn: DateTime(2027, 1, 3),
        today: changeDay,
      ),
      throwsArgumentError,
    );

    final revised = (await repository.loadAll()).first.goal;
    expect(revised.revisions.map((version) => version.target), [100, 150, 120]);
    expect(revised.progressOn(changeDay)!.remaining, 95);
    expect((await repository.loadAll()).last.goal.revisions.single.target, 40);

    await repository.saveContribution(
      goalId: existing.id,
      count: 30,
      day: start,
      today: changeDay,
    );
    final corrected = (await repository.loadAll()).first.goal;
    expect(corrected.revisions.map((version) => version.target), [
      100,
      150,
      120,
    ]);
    expect(corrected.progressOn(start)!.remaining, 70);
    expect(corrected.progressOn(changeDay)!.remaining, 90);
  });
}

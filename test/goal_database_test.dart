import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/data/backup/cumulative_backup_codec.dart';
import 'package:goal_tracker/data/goal_database.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';

void main() {
  test('orders contribution history by day and then descending ID', () async {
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

    final history = await repository.loadHistory(goalId);
    expect(history.map((entry) => entry.contribution.day), [
      newer,
      newer,
      older,
    ]);
    expect(history.map((entry) => entry.contribution.count), [30, 20, 10]);
    expect(history[0].id, greaterThan(history[1].id));
    expect(history[2].id, greaterThan(history[1].id));
  });

  test(
    'edits and deletes only the selected contribution for its own goal',
    () async {
      final database = GoalDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = DriftCumulativeGoalRepository(database);
      final firstDay = DateTime.utc(2027, 1, 1);
      final secondDay = DateTime.utc(2027, 1, 2);
      final today = DateTime.utc(2027, 1, 3);
      final goal = CumulativeGoal(
        name: 'テスト用の目標',
        target: 100,
        startsOn: firstDay,
        endsOn: secondDay,
      );
      final goalId = await repository.create(goal);
      final otherId = await repository.create(goal);

      await repository.saveContribution(
        goalId: goalId,
        count: 20,
        today: today,
        day: firstDay,
      );
      await repository.saveContribution(
        goalId: goalId,
        count: 5,
        today: today,
        day: firstDay,
      );
      final firstHistory = await repository.loadHistory(goalId);
      expect(firstHistory.map((entry) => entry.contribution.count), [5, 20]);
      final entryId = firstHistory.first.id;

      await expectLater(
        repository.saveContribution(
          goalId: otherId,
          count: 98,
          today: today,
          day: secondDay,
          contributionId: entryId,
        ),
        throwsStateError,
      );
      await expectLater(
        repository.deleteContribution(goalId: otherId, contributionId: entryId),
        throwsStateError,
      );
      await expectLater(
        repository.saveContribution(
          goalId: goalId,
          count: 98,
          today: today,
          day: today,
          contributionId: entryId,
        ),
        throwsArgumentError,
      );
      expect(
        (await repository.loadHistory(goalId)).first.contribution.count,
        5,
      );
      await repository.saveContribution(
        goalId: goalId,
        count: 10,
        today: today,
        day: secondDay,
        contributionId: entryId,
      );
      final edited = (await repository.loadHistory(goalId)).first;
      expect(edited.id, entryId);
      expect(edited.contribution.day, secondDay);
      expect(edited.contribution.count, 10);
      expect(
        (await repository.loadAll()).first.goal.progressOn(today)!.remaining,
        70,
      );

      await repository.deleteContribution(
        goalId: goalId,
        contributionId: entryId,
      );
      final goals = await repository.loadAll();
      expect(goals.first.goal.progressOn(today)!.remaining, 80);
      expect(goals.last.goal.contributions, isEmpty);
    },
  );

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
      await first.customStatement('DROP TABLE manual_activities');
      await first.customStatement('DROP TABLE manual_goals');
      await first.customStatement('DROP TABLE daily_habit_checks');
      await first.customStatement('DROP TABLE daily_habits');
      await first.customStatement('DROP TABLE goal_revisions');
      await first.customStatement('PRAGMA user_version = 1');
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

    final entry = (await repository.loadHistory(existing.id)).single;
    await repository.saveContribution(
      goalId: existing.id,
      contributionId: entry.id,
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

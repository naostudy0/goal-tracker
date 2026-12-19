import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/data/backup/cumulative_backup_codec.dart';
import 'package:goal_tracker/data/goal_database.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';

void main() {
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
      );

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
      expect(restored.progressOn(day)!.remaining, 75);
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
    await repository.record(goalId: secondId, count: 10, today: start);
    await expectLater(
      repository.record(
        goalId: existing.id,
        count: 50,
        today: DateTime(2027, 1, 11),
      ),
      throwsArgumentError,
    );
    await expectLater(
      repository.record(goalId: -1, count: 1, today: start),
      throwsStateError,
    );
    final goals = await repository.loadAll();
    final saved = goals.first.goal;
    expect(saved.name, 'テスト用の目標');
    expect(saved.endsOn, DateTime.utc(2027, 1, 10));
    expect(saved.contributions.single.day, DateTime.utc(2027, 1, 1));
    expect(saved.progressOn(start)!.remaining, 75);
    expect(goals.last.goal.progressOn(start)!.remaining, 30);
  });
}

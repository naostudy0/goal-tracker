import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/data/goal_database.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';

void main() {
  test('reopens saved contributions after closing the database', () async {
    final directory = await Directory.systemTemp.createTemp(
      'goal-tracker-test-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File.fromUri(directory.uri.resolve('test.sqlite'));
    final start = DateTime(2027, 1, 1);
    final deadline = DateTime(2027, 1, 10);
    final first = GoalDatabase(NativeDatabase(file));
    try {
      final repository = DriftCumulativeGoalRepository(first);
      expect(await repository.load(), isNull);
      await repository.create(
        CumulativeGoal(
          name: 'テスト用の目標',
          target: 100,
          startsOn: start,
          endsOn: deadline,
        ),
      );
      await repository.record(count: 25, today: start);
      await expectLater(
        repository.record(count: 50, today: DateTime(2027, 1, 11)),
        throwsArgumentError,
      );
    } finally {
      await first.close();
    }

    final reopened = GoalDatabase(NativeDatabase(file));
    addTearDown(reopened.close);
    final saved = (await DriftCumulativeGoalRepository(reopened).load())!;
    expect(saved.name, 'テスト用の目標');
    expect(saved.endsOn, DateTime.utc(2027, 1, 10));
    expect(saved.contributions.single.day, DateTime.utc(2027, 1, 1));
    expect(saved.progressOn(start)!.remaining, 75);
  });
}

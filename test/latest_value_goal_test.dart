import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/data/goal_database.dart';
import 'package:goal_tracker/data/latest_value_repository.dart';
import 'package:goal_tracker/data/manual_goal_repository.dart';
import 'package:goal_tracker/domain/latest_value_goal.dart';
import 'package:goal_tracker/domain/manual_goal.dart';

import 'support/schema_fixture.dart';

void main() {
  final start = DateTime.utc(2027, 1, 1);
  final today = DateTime.utc(2027, 1, 3, 12);
  LatestValueGoal goal([List<Measurement> data = const []]) => LatestValueGoal(
    name: '架空の測定',
    unit: 'kg',
    target: 6500,
    comparison: ValueComparison.atMost,
    startsOn: start,
    measurements: data,
  );

  test('converts decimal values exactly and rejects invalid precision', () {
    expect(parseMeasurement('65.2'), 6520);
    expect(parseMeasurement('-0.19'), -19);
    expect(formatMeasurement(-19), '-0.19');
    expect(formatMeasurement(6500), '65');
    for (final input in [
      '1e3',
      '0.001',
      '10000000',
      '9223372036854775809',
      '',
    ]) {
      expect(parseMeasurement(input), isNull);
    }
    expect(ValueComparison.atLeast.matches(6500, 6500), isTrue);
  });

  test('keeps the first achievement after a later value crosses back', () {
    final achieved = Measurement(day: start, recordedAt: today, value: 6490);
    final moreRecent = Measurement(day: today, recordedAt: today, value: 6600);
    final older = Measurement(day: today, recordedAt: start, value: 6650);
    final progress = goal([achieved, moreRecent, older]).progressOn(today);
    expect(progress.firstReachedOn, start);
    expect(progress.latest, same(moreRecent));
  });

  test(
    'upgrades version four and recomputes achievement after an edit',
    () async {
      final temp = await Directory.systemTemp.createTemp('latest-goal-test-');
      addTearDown(() => temp.delete(recursive: true));
      final file = File.fromUri(temp.uri.resolve('fixture.sqlite'));
      final old = GoalDatabase(NativeDatabase(file));
      try {
        await DriftManualGoalRepository(old)
            .create(ManualGoal(name: '旧版の目標', startsOn: start));
        await setFixtureSchemaVersion(old, 4);
      } finally {
        await old.close();
      }
      final db = GoalDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final repo = DriftLatestValueRepository(db);
      expect(
        (await DriftManualGoalRepository(db).loadAll()).single.goal.name,
        '旧版の目標',
      );
      final id = await repo.create(goal());
      await repo.saveMeasurement(
        goalId: id,
        day: start,
        now: today,
        value: 6490,
      );
      await repo.saveMeasurement(
        goalId: id,
        day: today,
        now: today,
        value: 6600,
      );
      final history = await repo.loadHistory(id);
      expect(history.map((entry) => entry.measurement.value), [6600, 6490]);
      expect(
        (await repo.load(id)).goal.progressOn(today).firstReachedOn,
        start,
      );
      await repo.saveMeasurement(
        goalId: id,
        day: start,
        now: today,
        value: 6520,
        measurementId: history.last.id,
      );
      expect(
        (await repo.load(id)).goal.progressOn(today).firstReachedOn,
        isNull,
      );
      await expectLater(
        repo.saveMeasurement(
          goalId: id,
          day: DateTime.utc(2027, 1, 4),
          now: today,
          value: 6600,
        ),
        throwsArgumentError,
      );
      await repo.deleteMeasurement(goalId: id, measurementId: history.first.id);
      expect((await repo.load(id)).goal.progressOn(today).latest!.value, 6520);
    },
  );
}

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/data/daily_habit_repository.dart';
import 'package:goal_tracker/data/goal_database.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';

void main() {
  final start = DateTime.utc(2027, 1, 1);
  final deadline = DateTime.utc(2027, 1, 7);
  final today = DateTime.utc(2027, 1, 9);

  test(
    'migrates version two and preserves one check per habit and day',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'habit-migration-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File.fromUri(directory.uri.resolve('fixture.sqlite'));
      final old = GoalDatabase(NativeDatabase(file));
      try {
        final cumulative = DriftCumulativeGoalRepository(old);
        await cumulative.create(
          CumulativeGoal(
            name: '架空の累積目標',
            target: 40,
            startsOn: start,
            contributions: [Contribution(day: start, count: 5)],
          ).revise(target: 50, endsOn: deadline, today: start),
        );
        await old.customStatement('DROP TABLE manual_activities');
        await old.customStatement('DROP TABLE manual_goals');
        await old.customStatement('DROP TABLE daily_habit_checks');
        await old.customStatement('DROP TABLE daily_habits');
        await old.customStatement('PRAGMA user_version = 2');
      } finally {
        await old.close();
      }

      final database = GoalDatabase(NativeDatabase(file));
      final habits = DriftDailyHabitRepository(database);
      final editable = DateTime.utc(2027, 1, 2);
      try {
        final saved = (await DriftCumulativeGoalRepository(
          database,
        ).loadAll()).single;
        expect(saved.goal.revisions.map((revision) => revision.target), [
          40,
          50,
        ]);
        expect(saved.goal.contributions.single.count, 5);
        await habits.create(name: 'ストレッチ', startsOn: start, endsOn: deadline);
        await habits.create(name: '読書', startsOn: start, endsOn: null);
        final items = await habits.loadAll();
        final id = items.first.id;

        await Future.wait([
          habits.saveCheck(
            habitId: id,
            day: editable,
            today: today,
            performed: true,
          ),
          habits.saveCheck(
            habitId: id,
            day: editable,
            today: today,
            performed: true,
          ),
        ]);
        await habits.saveCheck(
          habitId: id,
          day: editable,
          today: today,
          performed: false,
        );
        await habits.saveCheck(
          habitId: id,
          day: deadline,
          today: today,
          performed: true,
        );
        for (final day in [start, today, DateTime.utc(2027, 1, 10)]) {
          await expectLater(
            habits.saveCheck(
              habitId: id,
              day: day,
              today: today,
              performed: true,
            ),
            throwsArgumentError,
          );
        }
        await expectLater(
          habits.saveCheck(
            habitId: -1,
            day: editable,
            today: today,
            performed: true,
          ),
          throwsStateError,
        );

        final updated = await habits.loadAll();
        expect(updated.first.habit.checks, {editable: false, deadline: true});
        expect(updated.last.habit.checks, isEmpty);
      } finally {
        await database.close();
      }
      final reopened = GoalDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final reloaded = DriftDailyHabitRepository(reopened);
      final entry = (await reloaded.loadAll()).first;
      expect(entry.habit.checks, {editable: false, deadline: true});
      await reloaded.saveCheck(
        habitId: entry.id,
        day: editable,
        today: today,
        performed: null,
      );
      expect((await reloaded.loadAll()).first.habit.checks, {deadline: true});
    },
  );

  test('only an empty database accepts a cumulative backup', () async {
    final database = GoalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final habits = DriftDailyHabitRepository(database);
    final cumulative = DriftCumulativeGoalRepository(database);
    await habits.create(name: 'ストレッチ', startsOn: start, endsOn: null);
    final restored = await cumulative.restoreIntoEmpty(
      CumulativeGoal(name: '架空のバックアップ', target: 100, startsOn: start),
    );
    expect(restored, isFalse);
    expect(await cumulative.loadAll(), isEmpty);
    expect((await habits.loadAll()).single.habit.name, 'ストレッチ');
  });
}

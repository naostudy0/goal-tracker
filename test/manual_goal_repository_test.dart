import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/data/daily_habit_repository.dart';
import 'package:goal_tracker/data/goal_database.dart';
import 'package:goal_tracker/data/manual_goal_repository.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';
import 'package:goal_tracker/domain/manual_goal.dart';

void main() {
  test(
    'migrates habits and persists manual activities and achievement separately',
    () async {
      final temp = await Directory.systemTemp.createTemp('manual-goal-test-');
      addTearDown(() => temp.delete(recursive: true));
      final file = File.fromUri(temp.uri.resolve('test.sqlite'));
      final first = DateTime.utc(2027, 1, 1);
      final today = DateTime.utc(2027, 1, 3);
      final old = GoalDatabase(NativeDatabase(file));
      try {
        final habits = DriftDailyHabitRepository(old);
        await habits.create(name: '架空の習慣', startsOn: first, endsOn: null);
        await habits.saveCheck(
          habitId: (await habits.loadAll()).single.id,
          day: first,
          today: today,
          performed: true,
        );
        await old.customStatement('DROP TABLE manual_activities');
        await old.customStatement('DROP TABLE manual_goals');
        await old.customStatement('PRAGMA user_version = 3');
      } finally {
        await old.close();
      }

      final db = GoalDatabase(NativeDatabase(file));
      final manual = DriftManualGoalRepository(db);
      late final int id;
      try {
        final habit = (await DriftDailyHabitRepository(
          db,
        ).loadAll()).single.habit;
        expect(habit.checks, {first: true});
        id = await manual.create(ManualGoal(name: '架空の資格', startsOn: first));
        final other = await manual.create(
          ManualGoal(name: '別の目標', startsOn: first),
        );
        await manual.saveActivity(
          goalId: id,
          activity: ManualActivity(day: first, studyMinutes: 60),
          today: today,
        );
        final history = await manual.loadHistory(id);
        await expectLater(
          manual.saveActivity(
            goalId: other,
            activityId: history.single.id,
            activity: ManualActivity(day: first, studyMinutes: 3),
            today: today,
          ),
          throwsStateError,
        );
        await manual.saveActivity(
          goalId: id,
          activityId: history.single.id,
          activity: ManualActivity(day: first, conversationMinutes: 10),
          today: today,
        );
        expect((await manual.load(id)).goal.achievedOn, isNull);
        await manual.setAchievement(goalId: id, day: first, today: today);
      } finally {
        await db.close();
      }

      final reopened = GoalDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final repo = DriftManualGoalRepository(reopened);
      expect((await repo.load(id)).goal.progressOn(today).achievedOn, first);
      expect(
        (await repo.loadHistory(id)).single.activity.conversationMinutes,
        10,
      );
      await repo.setAchievement(goalId: id, day: null, today: today);
      expect((await repo.load(id)).goal.achievedOn, isNull);
      final entry = (await repo.loadHistory(id)).single;
      await repo.deleteActivity(goalId: id, activityId: entry.id);
      expect(await repo.loadHistory(id), isEmpty);
    },
  );

  test(
    'a manual goal independently prevents restore into an empty app',
    () async {
      final database = GoalDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final manual = DriftManualGoalRepository(database);
      final cumulative = DriftCumulativeGoalRepository(database);
      final first = DateTime.utc(2027, 1, 1);
      expect(await cumulative.canRestoreIntoEmpty(), isTrue);
      await manual.create(ManualGoal(name: '架空の手動目標', startsOn: first));
      expect(await cumulative.canRestoreIntoEmpty(), isFalse);
      expect(
        await cumulative.restoreIntoEmpty(
          CumulativeGoal(name: '復元のテスト', target: 1, startsOn: first),
        ),
        isFalse,
      );
      expect(await cumulative.loadAll(), isEmpty);
    },
  );
}

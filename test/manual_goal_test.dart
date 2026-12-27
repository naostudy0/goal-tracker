import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/domain/manual_goal.dart';

void main() {
  final start = DateTime.utc(2027, 1, 1);
  final second = DateTime.utc(2027, 1, 2);
  final deadline = DateTime.utc(2027, 1, 3);
  final later = DateTime.utc(2027, 1, 4);

  test('activity is saved without marking the goal as achieved', () {
    final activity = ManualActivity(
      day: start,
      studyMinutes: 60,
      conversationMinutes: 10,
      reflection: ' 聞き返しの練習 ',
    );
    final goal = ManualGoal(
      name: '英語で会話する',
      startsOn: start,
    ).recordActivity(activity, today: start);
    final progress = goal.progressOn(start);
    expect(progress.achievedOn, isNull);
    expect(progress.latestActivity, same(activity));
    expect(activity.reflection, '聞き返しの練習');
  });

  test('adds, changes and clears the achievement date independently', () {
    final goal = ManualGoal(
      name: '資格を取得する',
      startsOn: start,
      endsOn: deadline,
      activities: [ManualActivity(day: start, reflection: '模擬試験を受けた')],
    );
    final marked = goal.withAchievement(DateTime(2027, 1, 2, 20), today: later);
    expect(marked.progressOn(start).achievedOn, isNull);
    expect(marked.progressOn(second).achievedOn, second);

    final corrected = marked.withAchievement(deadline, today: later);
    expect(corrected.progressOn(later).achievedOn, deadline);
    final recorded = corrected.recordActivity(
      ManualActivity(day: deadline, reflection: '学習内容を整理した'),
      today: later,
    );
    final cleared = recorded.withAchievement(null, today: later);
    expect(cleared.progressOn(later).achievedOn, isNull);
    expect(cleared.activities, recorded.activities);
  });

  test(
    'rejects future or out-of-period dates for records and achievements',
    () {
      final goal = ManualGoal(
        name: '英語で会話する',
        startsOn: start,
        endsOn: deadline,
      );
      for (final day in [DateTime.utc(2026, 12, 31), deadline, later]) {
        expect(
          () => goal.withAchievement(day, today: second),
          throwsArgumentError,
        );
        expect(
          () => goal.recordActivity(
            ManualActivity(day: day, studyMinutes: 1),
            today: second,
          ),
          throwsArgumentError,
        );
      }
      expect(
        () => goal.withAchievement(later, today: later),
        throwsArgumentError,
      );
    },
  );

  test('shows the latest activity by calendar day and then save order', () {
    final firstActivity = ManualActivity(day: second, studyMinutes: 5);
    final latest = ManualActivity(day: second, conversationMinutes: 8);
    final backdated = ManualActivity(day: start, reflection: '練習した');
    final laterActivity = ManualActivity(day: later, studyMinutes: 10);
    final goal = ManualGoal(
      name: '英語で会話する',
      startsOn: start,
      activities: [firstActivity, latest, backdated, laterActivity],
    );
    expect(goal.progressOn(start).latestActivity, same(backdated));
    expect(goal.progressOn(second).latestActivity, same(latest));
  });

  test('keeps an explicit zero and rejects negative or empty activity', () {
    expect(ManualActivity(day: start, studyMinutes: 0).studyMinutes, 0);
    expect(
      () => ManualActivity(day: start, studyMinutes: -1),
      throwsArgumentError,
    );
    expect(
      () => ManualActivity(day: start, conversationMinutes: -1),
      throwsArgumentError,
    );
    expect(
      () => ManualActivity(day: start, reflection: '  '),
      throwsArgumentError,
    );
  });
}

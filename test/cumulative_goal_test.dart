import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';

void main() {
  test(
    'accepts past contributions within the goal and rejects future dates',
    () {
      final start = DateTime.utc(2027, 1, 2);
      final today = DateTime.utc(2027, 1, 3);
      final goal = CumulativeGoal(name: 'テスト用の目標', target: 10, startsOn: start);

      expect(
        goal.newContribution(count: 3, today: today, day: start).day,
        start,
      );
      for (final day in [DateTime.utc(2027, 1, 1), DateTime.utc(2027, 1, 4)]) {
        expect(
          () => goal.newContribution(count: 3, today: today, day: day),
          throwsArgumentError,
        );
      }
    },
  );

  final start = DateTime(2027, 1, 1);
  final deadline = DateTime(2027, 1, 10);

  test('includes today in the daily pace and excludes later entries', () {
    final goal = CumulativeGoal(
      name: 'テスト用の目標',
      target: 100,
      startsOn: start,
      endsOn: deadline,
      contributions: [
        Contribution(day: DateTime(2027, 1, 1), count: 20),
        Contribution(day: DateTime(2027, 1, 2), count: 5),
        Contribution(day: deadline, count: 80),
      ],
    );

    expect(goal.progressOn(DateTime(2026, 12, 31)), isNull);
    final progress = goal.progressOn(DateTime(2027, 1, 3))!;
    expect(progress.total, 25);
    expect(progress.remaining, 75);
    expect(progress.ratio, 0.25);
    expect(progress.dailyPace, 10);
    expect(goal.progressOn(deadline)!.dailyPace, 0);

    final after = goal.progressOn(DateTime(2027, 1, 11))!;
    expect(after.total, 105);
    expect(after.remaining, 0);
    expect(after.ratio, 1.05);
    expect(after.dailyPace, isNull);
  });

  test('accepts an explicit zero and rejects records outside the period', () {
    final goal = CumulativeGoal(
      name: 'テスト用の目標',
      target: 100,
      startsOn: start,
      endsOn: deadline,
    );
    expect(goal.newContribution(count: 0, today: start).count, 0);
    expect(
      () => goal.newContribution(count: -1, today: start),
      throwsArgumentError,
    );
    expect(
      () => goal.newContribution(count: 10, today: DateTime(2027, 1, 11)),
      throwsArgumentError,
    );
  });

  test('aggregates records by day and compares actual with ideal progress', () {
    final goal = CumulativeGoal(
      name: 'テスト用の目標',
      target: 100,
      startsOn: start,
      endsOn: deadline,
      contributions: [
        Contribution(day: DateTime(2027, 1, 2), count: 5),
        Contribution(day: DateTime(2027, 1, 5), count: 30),
        Contribution(day: start, count: 15),
        Contribution(day: start, count: 5),
      ],
    );
    final day = DateTime(2027, 1, 3);
    final history = goal.remainingHistoryOn(day)!;
    expect(history.actual.map((point) => point.elapsedDays), [0, 1, 2, 3]);
    expect(history.actual.map((point) => point.remaining), [100, 80, 75, 75]);
    expect(history.actual.last.remaining, goal.progressOn(day)!.remaining);
    expect(history.plannedDays, 10);
    expect(history.idealRemaining, 70);
  });

  test('clips actual and ideal progress to a one-day deadline', () {
    final goal = CumulativeGoal(
      name: 'テスト用の目標',
      target: 10,
      startsOn: start,
      endsOn: start,
    );
    expect(goal.remainingHistoryOn(DateTime(2026, 12, 31)), isNull);
    final history = goal.remainingHistoryOn(DateTime(2027, 1, 3))!;
    expect(history.through, calendarDay(start));
    expect(history.actual.map((point) => point.elapsedDays), [0, 1]);
    expect(history.actual.map((point) => point.remaining), [10, 10]);
    expect(history.plannedDays, 1);
    expect(history.idealRemaining, 0);
  });

  test('keeps the remainder at zero and omits the ideal for no deadline', () {
    final goal = CumulativeGoal(
      name: 'テスト用の目標',
      target: 10,
      startsOn: start,
      contributions: [Contribution(day: start, count: 20)],
    );
    final history = goal.remainingHistoryOn(DateTime(2027, 1, 3))!;
    expect(history.actual.map((point) => point.elapsedDays), [0, 1, 3]);
    expect(history.actual.map((point) => point.remaining), [10, 0, 0]);
    expect(history.plannedDays, isNull);
    expect(history.idealRemaining, isNull);
  });

  test(
    'uses the last revision on each day without resetting contributions',
    () {
      final changeDay = DateTime.utc(2027, 1, 4);
      final goal =
          CumulativeGoal(
                name: 'テスト用の目標',
                target: 100,
                startsOn: start,
                endsOn: deadline,
                contributions: [
                  Contribution(day: start, count: 25),
                  Contribution(day: changeDay, count: 10),
                ],
              )
              .revise(target: 120, endsOn: deadline, today: changeDay)
              .revise(target: 150, endsOn: null, today: changeDay);

      expect(goal.revisions.map((version) => version.target), [100, 120, 150]);
      expect(goal.progressOn(DateTime.utc(2027, 1, 3))!.remaining, 75);
      expect(goal.progressOn(changeDay)!.remaining, 115);
      expect(
        goal
            .remainingHistoryOn(changeDay)!
            .actual
            .map((point) => point.remaining),
        [100, 75, 115],
      );
      expect(goal.remainingHistoryOn(changeDay)!.idealRemaining, isNull);
      expect(
        goal.revise(target: 150, endsOn: null, today: changeDay),
        same(goal),
      );
      expect(
        () => goal.revise(target: 200, endsOn: deadline, today: start),
        throwsArgumentError,
      );
    },
  );
}

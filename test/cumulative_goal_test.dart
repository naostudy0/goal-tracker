import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';

void main() {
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
}

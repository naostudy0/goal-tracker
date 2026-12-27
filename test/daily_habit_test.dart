import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/domain/daily_habit.dart';

void main() {
  final first = DateTime.utc(2027, 1, 1);
  final second = DateTime.utc(2027, 1, 2);
  final third = DateTime.utc(2027, 1, 3);
  final fourth = DateTime.utc(2027, 1, 4);

  test('waits to count today until an explicit check is recorded', () {
    final empty = calculateDailyHabitProgress(
      startsOn: first,
      referenceDate: first,
      checks: {second: true},
    );
    expect(empty.countedDays, 0);
    expect(empty.completionRate, isNull);

    final skipped = calculateDailyHabitProgress(
      startsOn: first,
      referenceDate: first,
      checks: {DateTime(2027, 1, 1, 23, 30): false},
    );
    expect(skipped.countedDays, 1);
    expect(skipped.completionRate, 0);
    expect(skipped.currentStreak, 0);
  });

  test('recalculates streaks after a missed day is corrected', () {
    final checks = {first: true};
    final before = calculateDailyHabitProgress(
      startsOn: first,
      referenceDate: third,
      checks: checks,
    );
    expect(before.completionRate, 0.5);
    expect(before.currentStreak, 0);
    expect(before.longestStreak, 1);

    final after = calculateDailyHabitProgress(
      startsOn: first,
      referenceDate: third,
      checks: {...checks, second: true},
    );
    expect(after.completedDays, 2);
    expect(after.countedDays, 2);
    expect(after.currentStreak, 2);
    expect(after.longestStreak, 2);
  });

  test('freezes the period at the deadline and ignores checks after it', () {
    final progress = calculateDailyHabitProgress(
      startsOn: first,
      endsOn: second,
      referenceDate: fourth,
      checks: {first: true, third: true, fourth: true},
    );
    expect(progress.completedDays, 1);
    expect(progress.countedDays, 2);
    expect(progress.currentStreak, 0);
    expect(progress.longestStreak, 1);
    expect(progress.achieved, isFalse);

    final corrected = calculateDailyHabitProgress(
      startsOn: first,
      endsOn: second,
      referenceDate: fourth,
      checks: {first: true, second: true},
    );
    expect(corrected.achieved, isTrue);
  });
}

import 'cumulative_goal.dart';

abstract interface class CumulativeGoalRepository {
  Future<CumulativeGoal?> load();

  Future<void> create(CumulativeGoal goal);

  Future<void> record({required int count, required DateTime today});
}

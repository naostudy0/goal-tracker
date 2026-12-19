import 'cumulative_goal.dart';

typedef SavedCumulativeGoal = ({int id, CumulativeGoal goal});

abstract interface class CumulativeGoalRepository {
  Future<List<SavedCumulativeGoal>> loadAll();

  Future<int> create(CumulativeGoal goal);

  /// Inserts the backup only if the store is empty. The check and insertion
  /// must be atomic. Returns false if a goal already exists.
  Future<bool> restoreIntoEmpty(CumulativeGoal goal);

  Future<void> record({
    required int goalId,
    required int count,
    required DateTime today,
  });
}

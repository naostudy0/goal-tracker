import 'cumulative_goal.dart';

typedef SavedCumulativeGoal = ({int id, CumulativeGoal goal});

abstract interface class CumulativeGoalRepository {
  Future<List<SavedCumulativeGoal>> loadAll();

  Future<int> create(CumulativeGoal goal);

  Future<bool> canRestoreIntoEmpty();

  /// Inserts the backup only if the store is empty. The check and insertion
  /// must be atomic. Returns false if a goal already exists.
  Future<bool> restoreIntoEmpty(CumulativeGoal goal);

  Future<void> revise({
    required int goalId,
    required int target,
    required DateTime? endsOn,
    required DateTime today,
  });

  Future<Map<DateTime, int>> loadDailyCounts(int goalId);

  /// Saves the complete count for the chosen day. A move requires an empty destination.
  Future<void> saveContribution({
    required int goalId,
    required int count,
    required DateTime today,
    DateTime? day,
    DateTime? previousDay,
  });

  Future<void> deleteContribution({required int goalId, required DateTime day});
}

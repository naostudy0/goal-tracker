import 'cumulative_goal.dart';

typedef SavedCumulativeGoal = ({int id, CumulativeGoal goal});
typedef SavedContribution = ({int id, Contribution contribution});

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

  Future<List<SavedContribution>> loadHistory(int goalId);

  Future<void> saveContribution({
    required int goalId,
    required int count,
    required DateTime today,
    DateTime? day,
    int? contributionId,
  });

  Future<void> deleteContribution({
    required int goalId,
    required int contributionId,
  });
}

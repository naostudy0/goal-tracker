import 'manual_goal.dart';

typedef SavedManualGoal = ({int id, ManualGoal goal});
typedef SavedManualActivity = ({int id, ManualActivity activity});

abstract interface class ManualGoalRepository {
  Future<List<SavedManualGoal>> loadAll();
  Future<SavedManualGoal> load(int goalId);
  Future<List<SavedManualActivity>> loadHistory(int goalId);
  Future<int> create(ManualGoal goal);
  Future<void> saveActivity({
    required int goalId,
    required ManualActivity activity,
    required DateTime today,
    int? activityId,
  });
  Future<void> deleteActivity({required int goalId, required int activityId});
  Future<void> setAchievement({
    required int goalId,
    required DateTime? day,
    required DateTime today,
  });
}

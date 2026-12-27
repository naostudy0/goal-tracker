import 'latest_value_goal.dart';

typedef SavedLatestValueGoal = ({int id, LatestValueGoal goal});
typedef SavedMeasurement = ({int id, Measurement measurement});

abstract interface class LatestValueRepository {
  Future<List<SavedLatestValueGoal>> loadAll();
  Future<SavedLatestValueGoal> load(int goalId);
  Future<List<SavedMeasurement>> loadHistory(int goalId);
  Future<int> create(LatestValueGoal goal);
  Future<void> saveMeasurement({
    required int goalId,
    required DateTime day,
    required DateTime now,
    required int value,
    int? measurementId,
  });
  Future<void> deleteMeasurement({
    required int goalId,
    required int measurementId,
  });
}

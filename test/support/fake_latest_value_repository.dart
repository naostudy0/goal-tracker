import 'package:goal_tracker/domain/latest_value_goal.dart';
import 'package:goal_tracker/domain/latest_value_repository.dart';

class FakeLatestValueRepository implements LatestValueRepository {
  final _goals = <int, LatestValueGoal>{};

  @override
  Future<int> create(LatestValueGoal goal) async {
    final id = _goals.length + 1;
    _goals[id] = goal;
    return id;
  }

  @override
  Future<SavedLatestValueGoal> load(int goalId) async =>
      (id: goalId, goal: _goals[goalId]!);

  @override
  Future<List<SavedLatestValueGoal>> loadAll() async => [
    for (final row in _goals.entries) (id: row.key, goal: row.value),
  ];

  @override
  Future<List<SavedMeasurement>> loadHistory(int goalId) async {
    final entries = _goals[goalId]!.measurements;
    return [
      for (var i = 0; i < entries.length; i++) (id: i, measurement: entries[i]),
    ].reversed.toList();
  }

  @override
  Future<void> saveMeasurement({
    required int goalId,
    required DateTime day,
    required DateTime now,
    required int value,
    int? measurementId,
  }) async {
    final entries = [..._goals[goalId]!.measurements];
    if (measurementId == null) {
      entries.add(Measurement(day: day, recordedAt: now, value: value));
    } else {
      entries[measurementId] = Measurement(
        day: day,
        recordedAt: entries[measurementId].recordedAt,
        value: value,
      );
    }
    _replace(goalId, entries);
  }

  @override
  Future<void> deleteMeasurement({
    required int goalId,
    required int measurementId,
  }) async {
    _replace(
      goalId,
      [..._goals[goalId]!.measurements]..removeAt(measurementId),
    );
  }

  void _replace(int id, List<Measurement> values) {
    final goal = _goals[id]!;
    _goals[id] = LatestValueGoal(
      name: goal.name,
      unit: goal.unit,
      target: goal.target,
      comparison: goal.comparison,
      startsOn: goal.startsOn,
      endsOn: goal.endsOn,
      measurements: values,
    );
  }
}

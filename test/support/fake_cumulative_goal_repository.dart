import 'package:goal_tracker/domain/cumulative_goal.dart';
import 'package:goal_tracker/domain/cumulative_goal_repository.dart';

class FakeCumulativeGoalRepository implements CumulativeGoalRepository {
  FakeCumulativeGoalRepository([Iterable<CumulativeGoal> goals = const []]) {
    for (final goal in goals) {
      _goals[_goals.length + 1] = goal;
    }
  }

  final _goals = <int, CumulativeGoal>{};

  @override
  Future<List<SavedCumulativeGoal>> loadAll() async => [
    for (final entry in _goals.entries) (id: entry.key, goal: entry.value),
  ];

  @override
  Future<int> create(CumulativeGoal goal) async {
    final id = _goals.length + 1;
    _goals[id] = goal;
    return id;
  }

  @override
  Future<bool> restoreIntoEmpty(CumulativeGoal goal) async {
    if (_goals.isNotEmpty) return false;
    _goals[1] = goal;
    return true;
  }

  @override
  Future<void> record({
    required int goalId,
    required int count,
    required DateTime today,
  }) async {
    final current = _goals[goalId]!;
    _goals[goalId] = CumulativeGoal(
      name: current.name,
      target: current.target,
      startsOn: current.startsOn,
      endsOn: current.endsOn,
      contributions: [
        ...current.contributions,
        current.newContribution(count: count, today: today),
      ],
    );
  }
}

import 'package:goal_tracker/domain/cumulative_goal.dart';
import 'package:goal_tracker/domain/cumulative_goal_repository.dart';

class FakeCumulativeGoalRepository implements CumulativeGoalRepository {
  FakeCumulativeGoalRepository([Iterable<CumulativeGoal> goals = const []])
    : this.withOtherGoals(goals: goals);

  FakeCumulativeGoalRepository.withOtherGoals({
    Iterable<CumulativeGoal> goals = const [],
    this.hasOtherGoals,
  }) {
    for (final goal in goals) {
      _insert(goal);
    }
  }

  final Future<bool> Function()? hasOtherGoals;
  final _goals = <int, CumulativeGoal>{};
  final _history = <int, Map<int, Contribution>>{};
  int _nextContributionId = 1;

  int _insert(CumulativeGoal goal) {
    final id = _goals.length + 1;
    _goals[id] = goal;
    _history[id] = {
      for (final contribution in goal.contributions)
        _nextContributionId++: contribution,
    };
    return id;
  }

  @override
  Future<List<SavedCumulativeGoal>> loadAll() async => [
    for (final id in _goals.keys) (id: id, goal: _withHistory(id)),
  ];

  CumulativeGoal _withHistory(int id) {
    final goal = _goals[id]!;
    return CumulativeGoal(
      name: goal.name,
      target: goal.target,
      startsOn: goal.startsOn,
      endsOn: goal.endsOn,
      revisions: goal.revisions,
      contributions: _history[id]!.values,
    );
  }

  @override
  Future<int> create(CumulativeGoal goal) async => _insert(goal);

  @override
  Future<bool> canRestoreIntoEmpty() async {
    if (_goals.isNotEmpty || (await hasOtherGoals?.call() ?? false)) {
      return false;
    }
    return _goals.isEmpty;
  }

  @override
  Future<bool> restoreIntoEmpty(CumulativeGoal goal) async {
    if (!await canRestoreIntoEmpty() || _goals.isNotEmpty) return false;
    _insert(goal);
    return true;
  }

  @override
  Future<void> revise({
    required int goalId,
    required int target,
    required DateTime? endsOn,
    required DateTime today,
  }) async {
    _goals[goalId] = _withHistory(goalId)
        .revise(target: target, endsOn: endsOn, today: today);
  }

  @override
  Future<List<SavedContribution>> loadHistory(int goalId) async =>
      [
        for (final entry in _history[goalId]!.entries)
          (id: entry.key, contribution: entry.value),
      ]..sort((first, second) {
        final byDay = second.contribution.day.compareTo(first.contribution.day);
        return byDay == 0 ? second.id.compareTo(first.id) : byDay;
      });

  @override
  Future<void> saveContribution({
    required int goalId,
    required int count,
    required DateTime today,
    DateTime? day,
    int? contributionId,
  }) async {
    final current = _goals[goalId]!;
    final entries = _history[goalId]!;
    if (contributionId != null && !entries.containsKey(contributionId)) {
      throw StateError('Contribution not found.');
    }
    final contribution = current.newContribution(
      count: count,
      today: today,
      day: day,
    );
    entries[contributionId ?? _nextContributionId++] = contribution;
  }

  @override
  Future<void> deleteContribution({
    required int goalId,
    required int contributionId,
  }) async {
    if (_history[goalId]!.remove(contributionId) == null) {
      throw StateError('Contribution not found.');
    }
  }
}

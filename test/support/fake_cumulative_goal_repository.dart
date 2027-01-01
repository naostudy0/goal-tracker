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
  final _history = <int, List<Contribution>>{};

  int _insert(CumulativeGoal goal) {
    final id = _goals.length + 1;
    _goals[id] = goal;
    _history[id] = goal.contributions.toList();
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
      contributions: _history[id]!,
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
  Future<Map<DateTime, int>> loadDailyCounts(int goalId) async =>
      dailyContributionCounts(_history[goalId]!);

  @override
  Future<void> saveContribution({
    required int goalId,
    required int count,
    required DateTime today,
    DateTime? day,
    DateTime? previousDay,
  }) async {
    final entries = _history[goalId]!;
    final source = calendarDay(previousDay ?? day ?? today);
    final contribution = _goals[goalId]!.newContribution(
      count: count,
      today: today,
      day: day,
      previousCount: previousDay == null
          ? null
          : dailyContributionCounts(entries)[source],
    );
    if (source != contribution.day &&
        entries.any((entry) => entry.day == contribution.day)) {
      throw ArgumentError('The destination day already has a contribution.');
    }
    if (previousDay != null && !entries.any((entry) => entry.day == source)) {
      throw StateError('Contribution not found.');
    }
    final otherDays = entries
        .where((entry) => entry.day != source)
        .fold(0, (total, entry) => total + entry.count);
    if (count > CumulativeGoal.maxTotalCount - otherDays) {
      throw ArgumentError('The total exceeds the integer storage range.');
    }
    entries
      ..removeWhere((entry) => entry.day == source)
      ..add(contribution);
  }

  @override
  Future<void> deleteContribution({
    required int goalId,
    required DateTime day,
  }) async {
    final entries = _history[goalId]!;
    final before = entries.length;
    entries.removeWhere((entry) => entry.day == calendarDay(day));
    if (entries.length == before) throw StateError('Contribution not found.');
  }
}

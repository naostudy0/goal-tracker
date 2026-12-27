import 'package:goal_tracker/domain/manual_goal.dart';
import 'package:goal_tracker/domain/manual_goal_repository.dart';

class FakeManualGoalRepository implements ManualGoalRepository {
  final _goals = <int, ManualGoal>{};

  @override
  Future<int> create(ManualGoal goal) async {
    final id = _goals.length + 1;
    _goals[id] = goal;
    return id;
  }

  @override
  Future<List<SavedManualGoal>> loadAll() async => [
    for (final entry in _goals.entries) (id: entry.key, goal: entry.value),
  ];

  @override
  Future<SavedManualGoal> load(int goalId) async =>
      (id: goalId, goal: _goals[goalId]!);

  @override
  Future<List<SavedManualActivity>> loadHistory(int goalId) async {
    final entries = _goals[goalId]!.activities;
    return [
      for (var i = 0; i < entries.length; i++) (id: i, activity: entries[i]),
    ]..sort((a, b) {
      final byDay = b.activity.day.compareTo(a.activity.day);
      return byDay == 0 ? b.id.compareTo(a.id) : byDay;
    });
  }

  @override
  Future<void> saveActivity({
    required int goalId,
    required ManualActivity activity,
    required DateTime today,
    int? activityId,
  }) async {
    final goal = _goals[goalId]!;
    final updated = goal.recordActivity(activity, today: today);
    if (activityId == null) {
      _goals[goalId] = updated;
    } else {
      final entries = [...goal.activities];
      entries[activityId] = activity;
      _setActivities(goalId, entries);
    }
  }

  @override
  Future<void> deleteActivity({
    required int goalId,
    required int activityId,
  }) async {
    _setActivities(
      goalId,
      [..._goals[goalId]!.activities]..removeAt(activityId),
    );
  }

  void _setActivities(int goalId, List<ManualActivity> entries) {
    final goal = _goals[goalId]!;
    _goals[goalId] = ManualGoal(
      name: goal.name,
      startsOn: goal.startsOn,
      endsOn: goal.endsOn,
      achievedOn: goal.achievedOn,
      activities: entries,
    );
  }

  @override
  Future<void> setAchievement({
    required int goalId,
    required DateTime? day,
    required DateTime today,
  }) async {
    _goals[goalId] = _goals[goalId]!.withAchievement(day, today: today);
  }
}

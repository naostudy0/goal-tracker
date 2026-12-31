import 'package:goal_tracker/domain/goal_library.dart';

class FakeGoalLibrary implements GoalLibrary {
  FakeGoalLibrary([this.entries = const []]);
  final List<GoalListEntry> entries;

  @override
  Future<List<GoalListEntry>> loadAll({GoalKind? kind}) async => kind == null
      ? entries
      : entries.where((entry) => entry.key.kind == kind).toList();

  @override
  Future<void> edit(
    GoalKey key, {
    required String name,
    required String description,
    required String reason,
  }) async => throw UnsupportedError('This fixture is read-only.');

  @override
  Future<void> close(GoalKey key, DateTime today) async =>
      throw UnsupportedError('This fixture is read-only.');

  @override
  Future<bool> delete(GoalKey key, {required int expectedRecordCount}) async =>
      throw UnsupportedError('This fixture is read-only.');
}

import 'calendar_day.dart';

enum GoalKind {
  cumulative('累積'),
  habit('毎日の習慣'),
  manual('手動達成'),
  latest('最新値');

  const GoalKind(this.label);
  final String label;
}

typedef GoalKey = ({GoalKind kind, int id});

final class GoalListEntry {
  const GoalListEntry({
    required this.key,
    required this.name,
    required this.startsOn,
    required this.endsOn,
    required this.closedOn,
    required this.description,
    required this.reason,
    required this.recordCount,
  });

  final GoalKey key;
  final String name;
  final DateTime startsOn;
  final DateTime? endsOn;
  final DateTime? closedOn;
  final String? description;
  final String? reason;
  final int recordCount;

  static int compareByStartDate(GoalListEntry a, GoalListEntry b) {
    final byDate = b.startsOn.compareTo(a.startsOn);
    if (byDate != 0) return byDate;
    final byKind = a.key.kind.index.compareTo(b.key.kind.index);
    return byKind != 0 ? byKind : a.key.id.compareTo(b.key.id);
  }

  DateTime? get lastDay => closedOn ?? endsOn;

  bool overlapsYear(int year) {
    final end = lastDay;
    return startsOn.year <= year && (end == null || end.year >= year);
  }

  bool activeOn(DateTime referenceDate) {
    final day = calendarDay(referenceDate);
    final deadline = endsOn;
    return closedOn == null &&
        !day.isBefore(startsOn) &&
        (deadline == null || !day.isAfter(deadline));
  }
}

abstract interface class GoalLibrary {
  Future<List<GoalListEntry>> loadAll({GoalKind? kind});
  Future<void> edit(
    GoalKey key, {
    required String name,
    required String description,
    required String reason,
  });
  Future<void> close(GoalKey key, DateTime today);
  Future<bool> delete(GoalKey key, {required int expectedRecordCount});
}

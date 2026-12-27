/// A dated contribution to a cumulative goal.
final class Contribution {
  Contribution({required DateTime day, required this.count})
    : day = calendarDay(day) {
    if (count < 0 || count > CumulativeGoal.maxCount) {
      throw ArgumentError.value(count, 'count');
    }
  }

  final DateTime day;
  final int count;
}

/// The target and its contributions. Progress is derived from the records.
final class CumulativeGoal {
  CumulativeGoal({
    required String name,
    required this.target,
    required DateTime startsOn,
    DateTime? endsOn,
    Iterable<Contribution> contributions = const [],
  }) : name = name.trim(),
       startsOn = calendarDay(startsOn),
       endsOn = endsOn == null ? null : calendarDay(endsOn),
       contributions = List.unmodifiable(contributions) {
    if (this.name.isEmpty) throw ArgumentError.value(name, 'name');
    if (target < 1 || target > maxCount) {
      throw ArgumentError.value(target, 'target');
    }
    final deadline = this.endsOn;
    if (deadline != null && deadline.isBefore(this.startsOn)) {
      throw ArgumentError.value(endsOn, 'endsOn');
    }
    if (this.contributions.any((entry) => !_includes(entry.day))) {
      throw ArgumentError('Contributions must fall within the goal period.');
    }
  }

  static const maxCount = 999999999;

  final String name;
  final int target;
  final DateTime startsOn;
  final DateTime? endsOn;
  final List<Contribution> contributions;

  Contribution newContribution({
    required int count,
    required DateTime today,
    DateTime? day,
  }) {
    final contributionDay = calendarDay(day ?? today);
    if (!_includes(contributionDay) ||
        contributionDay.isAfter(calendarDay(today))) {
      throw ArgumentError('The goal is outside its recording period.');
    }
    return Contribution(day: contributionDay, count: count);
  }

  CumulativeProgress? progressOn(DateTime referenceDate) {
    final day = calendarDay(referenceDate);
    if (day.isBefore(startsOn)) return null;
    final total = contributions
        .where((entry) => !entry.day.isAfter(day))
        .fold(0, (total, entry) => total + entry.count);
    final remaining = _remainingAfter(total);
    final deadline = endsOn;
    final daysLeft = deadline == null ? 0 : deadline.difference(day).inDays + 1;
    return CumulativeProgress(
      total: total,
      remaining: remaining,
      ratio: total / target,
      dailyPace: daysLeft > 0 ? (remaining + daysLeft - 1) ~/ daysLeft : null,
    );
  }

  RemainingHistory? remainingHistoryOn(DateTime referenceDate) {
    final day = calendarDay(referenceDate);
    if (day.isBefore(startsOn)) return null;

    final deadline = endsOn;
    final through = deadline != null && day.isAfter(deadline) ? deadline : day;
    final elapsedDays = through.difference(startsOn).inDays + 1;
    final plannedDays = deadline == null
        ? null
        : deadline.difference(startsOn).inDays + 1;
    final countsByDay = <int, int>{};
    for (final entry in contributions) {
      if (entry.day.isAfter(through)) continue;
      final offset = entry.day.difference(startsOn).inDays + 1;
      countsByDay.update(
        offset,
        (total) => total + entry.count,
        ifAbsent: () => entry.count,
      );
    }

    final records = [RemainingPoint(elapsedDays: 0, remaining: target)];
    var total = 0;
    for (final offset in countsByDay.keys.toList()..sort()) {
      total += countsByDay[offset]!;
      final remaining = _remainingAfter(total);
      if (remaining != records.last.remaining) {
        records.add(RemainingPoint(elapsedDays: offset, remaining: remaining));
      }
    }
    if (records.last.elapsedDays < elapsedDays) {
      records.add(
        RemainingPoint(
          elapsedDays: elapsedDays,
          remaining: _remainingAfter(total),
        ),
      );
    }
    return RemainingHistory(
      through: through,
      plannedDays: plannedDays,
      actual: records,
      idealRemaining: plannedDays == null
          ? null
          : target * (plannedDays - elapsedDays) / plannedDays,
    );
  }

  int _remainingAfter(int total) => total < target ? target - total : 0;

  bool _includes(DateTime day) {
    final deadline = endsOn;
    return !day.isBefore(startsOn) &&
        (deadline == null || !day.isAfter(deadline));
  }
}

final class RemainingHistory {
  RemainingHistory({
    required this.through,
    required this.plannedDays,
    required List<RemainingPoint> actual,
    required this.idealRemaining,
  }) : actual = List.unmodifiable(actual);

  final DateTime through;
  final int? plannedDays;
  final List<RemainingPoint> actual;
  final double? idealRemaining;
}

final class RemainingPoint {
  const RemainingPoint({required this.elapsedDays, required this.remaining});

  final int elapsedDays;
  final int remaining;
}

final class CumulativeProgress {
  const CumulativeProgress({
    required this.total,
    required this.remaining,
    required this.ratio,
    required this.dailyPace,
  });

  final int total;
  final int remaining;
  final double ratio;
  final int? dailyPace;
}

/// Represent a calendar date without applying a time-zone conversion.
DateTime calendarDay(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day);

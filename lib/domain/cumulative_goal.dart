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

  Contribution newContribution({required int count, required DateTime today}) {
    final day = calendarDay(today);
    if (!_includes(day)) {
      throw ArgumentError('The goal is outside its recording period.');
    }
    return Contribution(day: day, count: count);
  }

  CumulativeProgress? progressOn(DateTime referenceDate) {
    final day = calendarDay(referenceDate);
    if (day.isBefore(startsOn)) return null;
    final total = contributions
        .where((entry) => !entry.day.isAfter(day))
        .fold(0, (total, entry) => total + entry.count);
    final remaining = total < target ? target - total : 0;
    final deadline = endsOn;
    final daysLeft = deadline == null ? 0 : deadline.difference(day).inDays + 1;
    return CumulativeProgress(
      total: total,
      remaining: remaining,
      ratio: total / target,
      dailyPace: daysLeft > 0 ? (remaining + daysLeft - 1) ~/ daysLeft : null,
    );
  }

  bool _includes(DateTime day) {
    final deadline = endsOn;
    return !day.isBefore(startsOn) &&
        (deadline == null || !day.isAfter(deadline));
  }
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

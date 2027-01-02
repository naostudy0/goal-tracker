import 'calendar_day.dart';

export 'calendar_day.dart' show calendarDay;

/// A dated contribution to a cumulative goal.
final class Contribution {
  Contribution({required DateTime day, required this.count})
    : day = calendarDay(day) {
    if (count < 0) {
      throw ArgumentError.value(count, 'count');
    }
  }

  final DateTime day;
  final int count;
}

Map<DateTime, int> dailyContributionCounts(
  Iterable<Contribution> contributions,
) {
  final counts = <DateTime, int>{};
  for (final entry in contributions) {
    counts.update(
      entry.day,
      (total) => total + entry.count,
      ifAbsent: () => entry.count,
    );
  }
  return counts;
}

final class CumulativeRevision {
  CumulativeRevision({
    required DateTime effectiveOn,
    required this.target,
    DateTime? endsOn,
  }) : effectiveOn = calendarDay(effectiveOn),
       endsOn = endsOn == null ? null : calendarDay(endsOn) {
    if (target < 1 || target > CumulativeGoal.maxCount) {
      throw ArgumentError.value(target, 'target');
    }
    if (this.endsOn case final deadline?
        when deadline.isBefore(this.effectiveOn)) {
      throw ArgumentError.value(endsOn, 'endsOn');
    }
  }

  final DateTime effectiveOn;
  final int target;
  final DateTime? endsOn;

  int? plannedDaysFrom(DateTime start) => switch (endsOn) {
    final deadline? => deadline.difference(start).inDays + 1,
    null => null,
  };
}

/// The target and its contributions. Progress is derived from the records.
final class CumulativeGoal {
  CumulativeGoal({
    required String name,
    required this.target,
    required DateTime startsOn,
    DateTime? endsOn,
    Iterable<Contribution> contributions = const [],
    Iterable<CumulativeRevision>? revisions,
  }) : name = name.trim(),
       startsOn = calendarDay(startsOn),
       endsOn = endsOn == null ? null : calendarDay(endsOn),
       contributions = List.unmodifiable(contributions),
       revisions = List.unmodifiable(
         revisions ??
             [
               CumulativeRevision(
                 effectiveOn: startsOn,
                 target: target,
                 endsOn: endsOn,
               ),
             ],
       ) {
    if (this.name.isEmpty) throw ArgumentError.value(name, 'name');
    final versions = this.revisions;
    if (versions.isEmpty ||
        versions.first.effectiveOn != this.startsOn ||
        versions.last.target != target ||
        versions.last.endsOn != this.endsOn) {
      throw ArgumentError('The revisions do not match the goal.');
    }
    for (var i = 1; i < versions.length; i++) {
      final previous = versions[i - 1];
      final day = versions[i].effectiveOn;
      final deadline = previous.endsOn;
      if (day.isBefore(previous.effectiveOn) ||
          (deadline != null && day.isAfter(deadline))) {
        throw ArgumentError('The revision is outside the prior goal period.');
      }
    }
    var total = 0;
    for (final entry in this.contributions) {
      if (!_includes(entry.day)) {
        throw ArgumentError('Contributions must fall within the goal period.');
      }
      if (entry.count > maxTotalCount - total) {
        throw ArgumentError('The total exceeds the integer storage range.');
      }
      total += entry.count;
    }
  }

  static const maxCount = 999999999;
  static const maxTotalCount = 0x7fffffffffffffff;

  // Editing a legacy daily total can preserve it or reduce it.
  static int contributionLimit(int? previousCount) =>
      previousCount != null && previousCount > maxCount
      ? previousCount
      : maxCount;

  final String name;
  final int target;
  final DateTime startsOn;
  final DateTime? endsOn;
  final List<Contribution> contributions;
  final List<CumulativeRevision> revisions;

  bool canReviseOn(DateTime day) {
    final effectiveOn = calendarDay(day);
    return _includes(effectiveOn) &&
        !effectiveOn.isBefore(revisions.last.effectiveOn);
  }

  CumulativeGoal revise({
    required int target,
    required DateTime? endsOn,
    required DateTime today,
  }) {
    if (!canReviseOn(today)) {
      throw ArgumentError('The goal is outside its revision period.');
    }
    final version = CumulativeRevision(
      effectiveOn: today,
      target: target,
      endsOn: endsOn,
    );
    if (version.target == this.target && version.endsOn == this.endsOn) {
      return this;
    }
    return CumulativeGoal(
      name: name,
      target: target,
      startsOn: startsOn,
      endsOn: version.endsOn,
      contributions: contributions,
      revisions: [...revisions, version],
    );
  }

  CumulativeRevision? revisionOn(DateTime referenceDate) {
    final day = calendarDay(referenceDate);
    if (day.isBefore(startsOn)) return null;
    return revisions.lastWhere((version) => !version.effectiveOn.isAfter(day));
  }

  Contribution newContribution({
    required int count,
    required DateTime today,
    DateTime? day,
    int? previousCount,
  }) {
    if (count > contributionLimit(previousCount)) {
      throw ArgumentError.value(count, 'count');
    }
    final contributionDay = calendarDay(day ?? today);
    if (!_includes(contributionDay) ||
        contributionDay.isAfter(calendarDay(today))) {
      throw ArgumentError('The goal is outside its recording period.');
    }
    return Contribution(day: contributionDay, count: count);
  }

  CumulativeProgress? progressOn(DateTime referenceDate) {
    final day = calendarDay(referenceDate);
    final version = revisionOn(day);
    if (version == null) return null;
    final total = contributions
        .where((entry) => !entry.day.isAfter(day))
        .fold(0, (total, entry) => total + entry.count);
    final remaining = _remainingAfter(total, version.target);
    final deadline = version.endsOn;
    final daysLeft = deadline == null ? 0 : deadline.difference(day).inDays + 1;
    return CumulativeProgress(
      total: total,
      remaining: remaining,
      ratio: total / version.target,
      dailyPace: daysLeft > 0 ? (remaining + daysLeft - 1) ~/ daysLeft : null,
    );
  }

  RemainingHistory? remainingHistoryOn(
    DateTime referenceDate, {
    Map<DateTime, int>? dailyCounts,
  }) {
    final day = calendarDay(referenceDate);
    final version = revisionOn(day);
    if (version == null) return null;
    final deadline = version.endsOn;
    final through = deadline != null && day.isAfter(deadline) ? deadline : day;
    final elapsedDays = through.difference(startsOn).inDays + 1;
    final plannedDays = version.plannedDaysFrom(startsOn);
    final countsByDay = {
      for (final entry
          in (dailyCounts ?? dailyContributionCounts(contributions)).entries)
        if (!entry.key.isAfter(through))
          entry.key.difference(startsOn).inDays + 1: entry.value,
    };

    final records = [
      RemainingPoint(elapsedDays: 0, remaining: revisions.first.target),
    ];
    final versionsByOffset = {
      for (final revision in revisions)
        if (!revision.effectiveOn.isAfter(through))
          revision.effectiveOn.difference(startsOn).inDays + 1: revision.target,
    };
    final offsets = {...countsByDay.keys, ...versionsByOffset.keys}.toList()
      ..sort();
    var total = 0;
    var activeTarget = revisions.first.target;
    for (final offset in offsets) {
      total += countsByDay[offset] ?? 0;
      activeTarget = versionsByOffset[offset] ?? activeTarget;
      final remaining = _remainingAfter(total, activeTarget);
      if (remaining != records.last.remaining) {
        records.add(RemainingPoint(elapsedDays: offset, remaining: remaining));
      }
    }
    if (records.last.elapsedDays < elapsedDays) {
      records.add(
        RemainingPoint(
          elapsedDays: elapsedDays,
          remaining: _remainingAfter(total, activeTarget),
        ),
      );
    }
    return RemainingHistory(
      through: through,
      plannedDays: plannedDays,
      actual: records,
      idealRemaining: plannedDays == null
          ? null
          : version.target * (plannedDays - elapsedDays) / plannedDays,
    );
  }

  int _remainingAfter(int total, int target) =>
      total < target ? target - total : 0;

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

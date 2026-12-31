import 'calendar_day.dart';

final class DailyHabit {
  DailyHabit({
    required String name,
    required DateTime startsOn,
    DateTime? endsOn,
    Map<DateTime, bool> checks = const {},
  }) : name = name.trim(),
       startsOn = calendarDay(startsOn),
       endsOn = endsOn == null ? null : calendarDay(endsOn),
       checks = Map.unmodifiable(_normalizeChecks(checks)) {
    if (this.name.isEmpty) throw ArgumentError.value(name, 'name');
    if (this.endsOn case final end? when end.isBefore(this.startsOn)) {
      throw ArgumentError.value(endsOn, 'endsOn');
    }
  }

  static const correctionDays = 7;

  final String name;
  final DateTime startsOn;
  final DateTime? endsOn;
  final Map<DateTime, bool> checks;

  bool canEdit(DateTime date, DateTime referenceDate) {
    final day = calendarDay(date);
    final today = calendarDay(referenceDate);
    final end = endsOn;
    return !day.isBefore(startsOn) &&
        (end == null || !day.isAfter(end)) &&
        !day.isAfter(today) &&
        today.difference(day).inDays <= correctionDays;
  }

  DateTime lastDayThrough(DateTime referenceDate) {
    final today = calendarDay(referenceDate);
    final end = endsOn;
    return end != null && end.isBefore(today) ? end : today;
  }

  DailyHabitProgress progressOn(DateTime referenceDate) =>
      calculateDailyHabitProgress(
        startsOn: startsOn,
        endsOn: endsOn,
        checks: checks,
        referenceDate: referenceDate,
      );
}

final class DailyHabitProgress {
  const DailyHabitProgress({
    required this.completedDays,
    required this.countedDays,
    required this.currentStreak,
    required this.longestStreak,
    required this.achieved,
  });

  final int completedDays;
  final int countedDays;
  final int currentStreak;
  final int longestStreak;
  final bool achieved;

  double? get completionRate =>
      countedDays == 0 ? null : completedDays / countedDays;
}

/// Uses one check per calendar date. A missing check counts from the next day.
DailyHabitProgress calculateDailyHabitProgress({
  required DateTime startsOn,
  required DateTime referenceDate,
  DateTime? endsOn,
  Map<DateTime, bool> checks = const {},
}) {
  final start = calendarDay(startsOn);
  final today = calendarDay(referenceDate);
  final end = endsOn == null ? null : calendarDay(endsOn);
  if (end != null && end.isBefore(start)) {
    throw ArgumentError.value(endsOn, 'endsOn');
  }

  final checksByDay = _normalizeChecks(checks);

  const oneDay = Duration(days: 1);
  final through = switch (end) {
    final lastDay? when today.isAfter(lastDay) => lastDay,
    _ when checksByDay.containsKey(today) => today,
    _ => today.subtract(oneDay),
  };
  if (through.isBefore(start)) {
    return const DailyHabitProgress(
      completedDays: 0,
      countedDays: 0,
      currentStreak: 0,
      longestStreak: 0,
      achieved: false,
    );
  }

  final completed = [
    for (final entry in checksByDay.entries)
      if (entry.value &&
          !entry.key.isBefore(start) &&
          !entry.key.isAfter(through))
        entry.key,
  ]..sort();

  var streak = 0;
  var longestStreak = 0;
  DateTime? previous;
  for (final day in completed) {
    streak = previous == day.subtract(oneDay) ? streak + 1 : 1;
    if (streak > longestStreak) longestStreak = streak;
    previous = day;
  }
  final countedDays = through.difference(start).inDays + 1;
  return DailyHabitProgress(
    completedDays: completed.length,
    countedDays: countedDays,
    currentStreak: previous == through ? streak : 0,
    longestStreak: longestStreak,
    achieved:
        end != null && today.isAfter(end) && completed.length == countedDays,
  );
}

Map<DateTime, bool> _normalizeChecks(Map<DateTime, bool> checks) {
  final byDay = <DateTime, bool>{};
  for (final entry in checks.entries) {
    final day = calendarDay(entry.key);
    if (byDay.containsKey(day)) {
      throw ArgumentError('A calendar date may only have one check.');
    }
    byDay[day] = entry.value;
  }
  return byDay;
}

import 'calendar_day.dart';

final class DailyHabitProgress {
  const DailyHabitProgress({
    required this.completedDays,
    required this.countedDays,
    required this.currentStreak,
    required this.longestStreak,
  });

  final int completedDays;
  final int countedDays;
  final int currentStreak;
  final int longestStreak;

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

  final checksByDay = <DateTime, bool>{};
  for (final entry in checks.entries) {
    final day = calendarDay(entry.key);
    if (checksByDay.containsKey(day)) {
      throw ArgumentError('A calendar date may only have one check.');
    }
    checksByDay[day] = entry.value;
  }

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
  return DailyHabitProgress(
    completedDays: completed.length,
    countedDays: through.difference(start).inDays + 1,
    currentStreak: previous == through ? streak : 0,
    longestStreak: longestStreak,
  );
}

import 'daily_habit.dart';

typedef SavedDailyHabit = ({int id, DailyHabit habit});

abstract interface class DailyHabitRepository {
  Future<List<SavedDailyHabit>> loadAll();

  Future<void> create({
    required String name,
    required DateTime startsOn,
    required DateTime? endsOn,
  });

  /// A null value removes the check and restores the unrecorded state.
  Future<void> saveCheck({
    required int habitId,
    required DateTime day,
    required DateTime today,
    required bool? performed,
  });
}

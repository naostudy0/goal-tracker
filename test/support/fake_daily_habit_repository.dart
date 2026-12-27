import 'package:goal_tracker/domain/calendar_day.dart';
import 'package:goal_tracker/domain/daily_habit.dart';
import 'package:goal_tracker/domain/daily_habit_repository.dart';

class FakeDailyHabitRepository implements DailyHabitRepository {
  FakeDailyHabitRepository([Iterable<DailyHabit> habits = const []]) {
    for (final habit in habits) {
      _habits[_habits.length + 1] = habit;
    }
  }

  final _habits = <int, DailyHabit>{};

  @override
  Future<List<SavedDailyHabit>> loadAll() async => [
    for (final entry in _habits.entries) (id: entry.key, habit: entry.value),
  ];

  @override
  Future<void> create({
    required String name,
    required DateTime startsOn,
    required DateTime? endsOn,
  }) async {
    _habits[_habits.length + 1] = DailyHabit(
      name: name,
      startsOn: startsOn,
      endsOn: endsOn,
    );
  }

  @override
  Future<void> saveCheck({
    required int habitId,
    required DateTime day,
    required DateTime today,
    required bool? performed,
  }) async {
    final habit = _habits[habitId]!;
    if (!habit.canEdit(day, today)) throw ArgumentError.value(day);
    final checks = {...habit.checks};
    final date = calendarDay(day);
    if (performed == null) {
      checks.remove(date);
    } else {
      checks[date] = performed;
    }
    _habits[habitId] = DailyHabit(
      name: habit.name,
      startsOn: habit.startsOn,
      endsOn: habit.endsOn,
      checks: checks,
    );
  }
}

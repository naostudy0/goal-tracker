import 'calendar_day.dart';

final class ManualActivity {
  ManualActivity({
    required DateTime day,
    this.studyMinutes,
    this.conversationMinutes,
    String? reflection,
  }) : day = calendarDay(day),
       reflection = switch (reflection?.trim()) {
         '' => null,
         final value => value,
       } {
    if (studyMinutes case final minutes? when minutes < 0) {
      throw ArgumentError.value(minutes, 'studyMinutes');
    }
    if (conversationMinutes case final minutes? when minutes < 0) {
      throw ArgumentError.value(minutes, 'conversationMinutes');
    }
    if (studyMinutes == null &&
        conversationMinutes == null &&
        this.reflection == null) {
      throw ArgumentError('An activity needs at least one value.');
    }
  }

  final DateTime day;
  final int? studyMinutes;
  final int? conversationMinutes;
  final String? reflection;
}

typedef ManualGoalProgress = ({
  DateTime? achievedOn,
  ManualActivity? latestActivity,
});

/// Activities and the user's achievement date are separate.
final class ManualGoal {
  ManualGoal({
    required String name,
    required DateTime startsOn,
    DateTime? endsOn,
    DateTime? achievedOn,
    Iterable<ManualActivity> activities = const [],
  }) : name = name.trim(),
       startsOn = calendarDay(startsOn),
       endsOn = endsOn == null ? null : calendarDay(endsOn),
       achievedOn = achievedOn == null ? null : calendarDay(achievedOn),
       activities = List.unmodifiable(activities) {
    if (this.name.isEmpty) throw ArgumentError.value(name, 'name');
    if (this.endsOn case final end? when end.isBefore(this.startsOn)) {
      throw ArgumentError.value(endsOn, 'endsOn');
    }
    if (this.achievedOn case final day? when !_includes(day)) {
      throw ArgumentError.value(achievedOn, 'achievedOn');
    }
    if (this.activities.any((activity) => !_includes(activity.day))) {
      throw ArgumentError('Activities must fall within the goal period.');
    }
  }

  final String name;
  final DateTime startsOn;
  final DateTime? endsOn;
  final DateTime? achievedOn;

  /// Kept in save order so that same-day activities have a stable order.
  final List<ManualActivity> activities;

  DateTime lastRecordableDay(DateTime referenceDate) {
    final today = calendarDay(referenceDate);
    final end = endsOn;
    return end != null && end.isBefore(today) ? end : today;
  }

  ManualGoal recordActivity(
    ManualActivity activity, {
    required DateTime today,
  }) {
    _validateDay(activity.day, today);
    return ManualGoal(
      name: name,
      startsOn: startsOn,
      endsOn: endsOn,
      achievedOn: achievedOn,
      activities: [...activities, activity],
    );
  }

  /// A null date removes the achievement without changing activity records.
  ManualGoal withAchievement(DateTime? date, {required DateTime today}) {
    final day = date == null ? null : calendarDay(date);
    if (day != null) _validateDay(day, today);
    if (day == achievedOn) return this;
    return ManualGoal(
      name: name,
      startsOn: startsOn,
      endsOn: endsOn,
      achievedOn: day,
      activities: activities,
    );
  }

  ManualGoalProgress progressOn(DateTime referenceDate) {
    final day = calendarDay(referenceDate);
    ManualActivity? latest;
    for (final activity in activities) {
      if (!activity.day.isAfter(day) &&
          (latest == null || !activity.day.isBefore(latest.day))) {
        latest = activity;
      }
    }
    final achievement = achievedOn;
    return (
      achievedOn: achievement != null && !achievement.isAfter(day)
          ? achievement
          : null,
      latestActivity: latest,
    );
  }

  void _validateDay(DateTime day, DateTime today) {
    if (!_includes(day) || day.isAfter(calendarDay(today))) {
      throw ArgumentError.value(day, 'day');
    }
  }

  bool _includes(DateTime day) {
    final end = endsOn;
    return !day.isBefore(startsOn) && (end == null || !day.isAfter(end));
  }
}

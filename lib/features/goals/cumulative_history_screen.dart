import 'package:material_ui/material_ui.dart';

import '../../domain/cumulative_goal.dart';
import '../../domain/cumulative_goal_repository.dart';
import '../shared/record_calendar.dart';
import 'contribution_editor.dart';

class CumulativeCalendar extends StatefulWidget {
  const CumulativeCalendar({
    super.key,
    required this.repository,
    required this.savedGoal,
    required this.today,
    required this.referenceDay,
    this.closedOn,
    required this.onChanged,
    this.onAdditional,
  });

  final CumulativeGoalRepository repository;
  final SavedCumulativeGoal savedGoal;
  final DateTime Function() today;
  final DateTime referenceDay;
  final DateTime? closedOn;
  final VoidCallback onChanged;
  final VoidCallback? onAdditional;

  @override
  State<CumulativeCalendar> createState() => _CumulativeCalendarState();
}

class _CumulativeCalendarState extends State<CumulativeCalendar> {
  Future<void> _edit(
    DateTime day,
    int? count,
    Map<DateTime, int> counts,
  ) async {
    final changed = await showContributionEditor(
      context,
      repository: widget.repository,
      savedGoal: widget.savedGoal,
      today: widget.today,
      day: day,
      savedCount: count,
      calendarCounts: counts,
      onAdditional: widget.onAdditional,
    );
    if (mounted && changed == true) {
      widget.onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final goal = widget.savedGoal.goal;
    final today = widget.referenceDay;
    final counts = dailyContributionCounts(goal.contributions);
    final lastDay = widget.closedOn ?? lastRecordableDay(goal, today);
    final lastVisibleDay = counts.keys.fold(lastDay, (last, day) {
      return day.isAfter(last) ? day : last;
    });
    return RecordCalendar(
      today: today,
      firstDay: goal.startsOn,
      lastDay: lastVisibleDay,
      initialDay: lastDay,
      legend: const [
        CalendarLegend(Icons.check, '記録済み'),
        CalendarLegend(Icons.add, '未記録'),
        CalendarLegend(Icons.remove, '入力不可'),
      ],
      markForDay: (day, editable) {
        final count = counts[day];
        return CalendarDayMark(
          label: count == null ? '未記録' : '記録済み、$count 回',
          text: count == null ? null : '$count 回',
          icon: !editable
              ? Icons.remove
              : count == null
              ? Icons.add
              : Icons.check,
          highlighted: count != null,
          recorded: count != null,
        );
      },
      canEdit: (day) =>
          widget.closedOn == null &&
          !day.isBefore(goal.startsOn) &&
          !day.isAfter(lastDay),
      onEdit: (day) => _edit(day, counts[day], counts),
    );
  }
}

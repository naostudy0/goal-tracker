import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/daily_habit.dart';
import '../../domain/daily_habit_repository.dart';
import '../goals/home_goal_card.dart';
import '../shared/record_calendar.dart';

String _checkLabel(bool? value) => switch (value) {
  true => '実施',
  false => '未実施',
  null => '未記録',
};

class DailyHabitCard extends StatelessWidget {
  const DailyHabitCard({
    super.key,
    required this.habit,
    required this.referenceDay,
    required this.onRecord,
    required this.onHistory,
    this.onAddJournal,
  });

  final DailyHabit habit;
  final DateTime referenceDay;
  final VoidCallback? onRecord;
  final VoidCallback onHistory;
  final VoidCallback? onAddJournal;

  @override
  Widget build(BuildContext context) {
    final today = habit.checks[referenceDay];
    final progress = habit.progressOn(referenceDay);
    return HomeGoalCard(
      name: habit.name,
      kind: '毎日の習慣',
      status: '今日 ${_checkLabel(today)}',
      primary: true,
      onOpen: onHistory,
      onAddJournal: onAddJournal,
      action: '実施した',
      onRecord: today == true ? null : onRecord,
      summary: _ProgressText(progress, compact: true),
    );
  }
}

class _ProgressText extends StatelessWidget {
  const _ProgressText(this.progress, {this.compact = false});

  final DailyHabitProgress progress;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final rate = progress.completionRate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          rate == null
              ? '実施率 集計前'
              : '実施率 ${(rate * 100).toStringAsFixed(1)}%（${progress.completedDays}/${progress.countedDays}日）',
        ),
        Text(
          compact
              ? '連続 ${progress.currentStreak}日'
              : '連続 ${progress.currentStreak}日・最長 ${progress.longestStreak}日',
        ),
      ],
    );
  }
}

enum _CheckChange {
  performed(true),
  skipped(false),
  clear(null);

  const _CheckChange(this.value);
  final bool? value;
}

class DailyHabitHistoryScreen extends StatefulWidget {
  const DailyHabitHistoryScreen({
    super.key,
    required this.savedHabit,
    required this.repository,
    required this.today,
    this.closedOn,
    required this.referenceDay,
    this.menu,
    this.extras,
    this.onChanged,
  });

  final SavedDailyHabit savedHabit;
  final DailyHabitRepository repository;
  final DateTime Function() today;
  final DateTime? closedOn;
  final ValueListenable<DateTime> referenceDay;
  final Widget? menu;
  final Widget? extras;
  final VoidCallback? onChanged;

  @override
  State<DailyHabitHistoryScreen> createState() =>
      _DailyHabitHistoryScreenState();
}

class _DailyHabitHistoryScreenState extends State<DailyHabitHistoryScreen> {
  late final _checks = {...widget.savedHabit.habit.checks};
  bool _saving = false;

  @override
  void didUpdateWidget(covariant DailyHabitHistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final checks = widget.savedHabit.habit.checks;
    if (!identical(oldWidget.savedHabit.habit.checks, checks)) {
      _checks
        ..clear()
        ..addAll(checks);
    }
  }

  Future<void> _edit(DateTime day) async {
    if (_saving) return;
    final dates = MaterialLocalizations.of(context);
    final change = await showDialog<_CheckChange>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(dates.formatFullDate(day)),
        children: [
          ListTile(
            title: const Text('実施'),
            onTap: () => Navigator.pop(context, _CheckChange.performed),
          ),
          ListTile(
            title: const Text('未実施'),
            onTap: () => Navigator.pop(context, _CheckChange.skipped),
          ),
          if (_checks.containsKey(day))
            ListTile(
              title: const Text('記録を解除'),
              onTap: () => Navigator.pop(context, _CheckChange.clear),
            ),
        ],
      ),
    );
    if (mounted && change != null) await _save(day, change);
  }

  Future<void> _save(DateTime day, _CheckChange change) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.repository.saveCheck(
        habitId: widget.savedHabit.id,
        day: day,
        today: widget.today(),
        performed: change.value,
      );
      if (!mounted) return;
      setState(() {
        if (change.value case final value?) {
          _checks[day] = value;
        } else {
          _checks.remove(day);
        }
      });
      widget.onChanged?.call();
    } on ArgumentError {
      _showError('この日は訂正できる期間を過ぎています。');
    } catch (_) {
      _showError('保存できませんでした。もう一度お試しください。');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final habit = widget.savedHabit.habit;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: const Text('習慣の履歴'), actions: [?widget.menu]),
        body: ValueListenableBuilder(
          valueListenable: widget.referenceDay,
          builder: (context, today, _) {
            final closedOn = widget.closedOn;
            final last = closedOn ?? habit.lastDayThrough(today);
            final progress = calculateDailyHabitProgress(
              startsOn: habit.startsOn,
              endsOn: closedOn ?? habit.endsOn,
              checks: _checks,
              referenceDate: closedOn == null
                  ? today
                  : closedOn.add(const Duration(days: 1)),
            );
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      habit.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    _ProgressText(progress),
                    if (closedOn != null) const Text('終了済み'),
                    if (progress.achieved &&
                        (closedOn == null || closedOn == habit.endsOn))
                      const Text('達成しました'),
                    if (last.isBefore(habit.startsOn))
                      const Text('習慣の開始前です。')
                    else ...[
                      const SizedBox(height: 16),
                      Text(
                        '記録カレンダー',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (closedOn == null)
                        const Text(
                          '訂正できるのは、今日と過去${DailyHabit.correctionDays}日です。',
                        ),
                      RecordCalendar(
                        today: today,
                        firstDay: habit.startsOn,
                        lastDay: last,
                        legend: const [
                          CalendarLegend(Icons.check, '実施'),
                          CalendarLegend(Icons.close, '未実施'),
                          CalendarLegend(Icons.circle_outlined, '未記録'),
                          CalendarLegend(Icons.remove, '対象外'),
                        ],
                        markForDay: (day, _) =>
                            day.isBefore(habit.startsOn) || day.isAfter(last)
                            ? const CalendarDayMark(
                                label: '対象外',
                                icon: Icons.remove,
                              )
                            : _habitMark(_checks[day]),
                        canEdit: (day) =>
                            !_saving &&
                            closedOn == null &&
                            habit.canEdit(day, today),
                        onEdit: _edit,
                      ),
                    ],
                    ?widget.extras,
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

CalendarDayMark _habitMark(bool? value) => CalendarDayMark(
  label: _checkLabel(value),
  icon: switch (value) {
    true => Icons.check,
    false => Icons.close,
    null => Icons.circle_outlined,
  },
  recorded: value != null,
  highlighted: value == true,
);

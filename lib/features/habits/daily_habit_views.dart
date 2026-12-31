import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/daily_habit.dart';
import '../../domain/daily_habit_repository.dart';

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
  });

  final DailyHabit habit;
  final DateTime referenceDay;
  final VoidCallback? onRecord;
  final VoidCallback? onHistory;

  @override
  Widget build(BuildContext context) {
    final deadline = habit.endsOn;
    final expired = deadline != null && referenceDay.isAfter(deadline);
    final started = !referenceDay.isBefore(habit.startsOn);
    final today = habit.checks[referenceDay];
    final progress = habit.progressOn(referenceDay);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(habit.name, style: Theme.of(context).textTheme.headlineSmall),
            if (deadline != null)
              Text(
                '期限 ${MaterialLocalizations.of(context).formatMediumDate(deadline)}',
              ),
            const SizedBox(height: 8),
            if (!started)
              const Text('習慣の開始前です。')
            else if (expired)
              Text(progress.achieved ? '達成しました' : '期間が終了しました。')
            else
              Text('今日 ${_checkLabel(today)}'),
            _ProgressText(progress),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (started && !expired && today != true)
                  FilledButton(onPressed: onRecord, child: const Text('実施')),
                TextButton(onPressed: onHistory, child: const Text('習慣の履歴')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressText extends StatelessWidget {
  const _ProgressText(this.progress);

  final DailyHabitProgress progress;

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
        Text('連続 ${progress.currentStreak}日・最長 ${progress.longestStreak}日'),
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
  });

  final SavedDailyHabit savedHabit;
  final DailyHabitRepository repository;
  final DateTime Function() today;
  final DateTime? closedOn;
  final ValueListenable<DateTime> referenceDay;

  @override
  State<DailyHabitHistoryScreen> createState() =>
      _DailyHabitHistoryScreenState();
}

class _DailyHabitHistoryScreenState extends State<DailyHabitHistoryScreen> {
  late final _checks = {...widget.savedHabit.habit.checks};
  bool _saving = false;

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
    final localizations = MaterialLocalizations.of(context);
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: const Text('習慣の履歴')),
        body: ValueListenableBuilder(
          valueListenable: widget.referenceDay,
          builder: (context, today, _) {
            final closedOn = widget.closedOn;
            final last = closedOn ?? habit.lastDayThrough(today);
            final days = last.difference(habit.startsOn).inDays + 1;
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
                child: ListView.builder(
                  itemCount: days < 1 ? 2 : days + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                            if (closedOn == null)
                              const Text(
                                '訂正できるのは、今日と過去${DailyHabit.correctionDays}日です。',
                              ),
                          ],
                        ),
                      );
                    }
                    if (days < 1) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('習慣の開始前です。'),
                      );
                    }
                    final day = last.subtract(Duration(days: index - 1));
                    return ListTile(
                      title: Text(localizations.formatFullDate(day)),
                      subtitle: Text(_checkLabel(_checks[day])),
                      trailing: closedOn == null && habit.canEdit(day, today)
                          ? PopupMenuButton<_CheckChange>(
                              enabled: !_saving,
                              tooltip: '記録を訂正',
                              onSelected: (change) => _save(day, change),
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: _CheckChange.performed,
                                  child: Text('実施'),
                                ),
                                PopupMenuItem(
                                  value: _CheckChange.skipped,
                                  child: Text('未実施'),
                                ),
                                PopupMenuItem(
                                  value: _CheckChange.clear,
                                  child: Text('記録を解除'),
                                ),
                              ],
                            )
                          : null,
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

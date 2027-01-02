import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/cumulative_goal_repository.dart';
import 'contribution_editor.dart';
import 'cumulative_remaining_chart.dart';

class CumulativeHistoryScreen extends StatefulWidget {
  const CumulativeHistoryScreen({
    super.key,
    required this.repository,
    required this.savedGoal,
    required this.today,
    required this.referenceDay,
    this.closedOn,
  });

  final CumulativeGoalRepository repository;
  final SavedCumulativeGoal savedGoal;
  final DateTime Function() today;
  final ValueListenable<DateTime> referenceDay;
  final DateTime? closedOn;

  @override
  State<CumulativeHistoryScreen> createState() =>
      _CumulativeHistoryScreenState();
}

class _CumulativeHistoryScreenState extends State<CumulativeHistoryScreen> {
  DateTime? _selectedMonth;
  late var _history = widget.repository.loadDailyCounts(widget.savedGoal.id);

  void _reload() {
    setState(() {
      _history = widget.repository.loadDailyCounts(widget.savedGoal.id);
    });
  }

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
    );
    if (mounted && changed == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final goal = widget.savedGoal.goal;
    return Scaffold(
      appBar: AppBar(title: const Text('記録履歴')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: FutureBuilder(
            future: _history,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('記録を読み込めませんでした。'),
                      TextButton(onPressed: _reload, child: const Text('やり直す')),
                    ],
                  ),
                );
              }
              return ValueListenableBuilder(
                valueListenable: widget.referenceDay,
                builder: (context, today, _) {
                  final counts = snapshot.data!;
                  var lastDay = lastRecordableDay(goal, today);
                  if (widget.closedOn case final closedOn?
                      when closedOn.isBefore(lastDay)) {
                    lastDay = closedOn;
                  }
                  final firstMonth = _monthStart(goal.startsOn);
                  var lastMonth = _monthStart(lastDay);
                  for (final day in counts.keys) {
                    if (day.isAfter(lastMonth)) lastMonth = _monthStart(day);
                  }
                  if (lastMonth.isBefore(firstMonth)) lastMonth = firstMonth;
                  var month = _selectedMonth ?? _monthStart(lastDay);
                  if (month.isBefore(firstMonth)) month = firstMonth;
                  if (month.isAfter(lastMonth)) month = lastMonth;

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          goal.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            tooltip: '前の月',
                            onPressed: month.isAfter(firstMonth)
                                ? () => setState(
                                    () =>
                                        _selectedMonth = _monthStart(month, -1),
                                  )
                                : null,
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Expanded(
                            child: Text(
                              MaterialLocalizations.of(context)
                                  .formatMonthYear(month),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          IconButton(
                            tooltip: '次の月',
                            onPressed: month.isBefore(lastMonth)
                                ? () => setState(
                                    () =>
                                        _selectedMonth = _monthStart(month, 1),
                                  )
                                : null,
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                      _MonthCalendar(
                        month: month,
                        today: today,
                        start: goal.startsOn,
                        end: lastDay,
                        counts: counts,
                        onEdit: widget.closedOn == null
                            ? (day, count) => _edit(day, count, counts)
                            : null,
                      ),
                      if (!lastDay.isBefore(goal.startsOn))
                        ExpansionTile(
                          key: const PageStorageKey('history-chart'),
                          title: const Text('残り回数のグラフ'),
                          maintainState: true,
                          children: [
                            CumulativeRemainingChart(
                              key: const PageStorageKey(
                                'ideal-line-visibility',
                              ),
                              goal: goal,
                              referenceDay: lastDay,
                              dailyCounts: counts,
                            ),
                          ],
                        ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

DateTime _monthStart(DateTime day, [int offset = 0]) =>
    DateTime.utc(day.year, day.month + offset);

class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({
    required this.month,
    required this.today,
    required this.start,
    required this.end,
    required this.counts,
    required this.onEdit,
  });

  final DateTime month;
  final DateTime today;
  final DateTime start;
  final DateTime end;
  final Map<DateTime, int> counts;
  final void Function(DateTime, int?)? onEdit;

  @override
  Widget build(BuildContext context) {
    final dates = MaterialLocalizations.of(context);
    final firstWeekday = dates.firstDayOfWeekIndex;
    final leading = (month.weekday - firstWeekday) % DateTime.daysPerWeek;
    final days = _monthStart(month, 1).difference(month).inDays;
    final weeks = (leading + days + 6) ~/ DateTime.daysPerWeek;

    return Table(
      children: [
        TableRow(
          children: [
            for (var column = 0; column < DateTime.daysPerWeek; column++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  dates.narrowWeekdays[(firstWeekday + column) %
                      DateTime.daysPerWeek],
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
        for (var week = 0; week < weeks; week++)
          TableRow(
            children: [
              for (var column = 0; column < DateTime.daysPerWeek; column++)
                _cell(week * DateTime.daysPerWeek + column - leading + 1, days),
            ],
          ),
      ],
    );
  }

  Widget _cell(int dayOfMonth, int days) {
    if (dayOfMonth < 1 || dayOfMonth > days) return const SizedBox.shrink();
    final day = DateTime.utc(month.year, month.month, dayOfMonth);
    final count = counts[day];
    final inPeriod = !day.isBefore(start) && !day.isAfter(end);
    return _CalendarDay(
      day: day,
      count: count,
      today: day == today,
      onTap: inPeriod && onEdit != null ? () => onEdit!(day, count) : null,
    );
  }
}

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.day,
    required this.count,
    required this.today,
    required this.onTap,
  });

  final DateTime day;
  final int? count;
  final bool today;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dates = MaterialLocalizations.of(context);
    final value = count;
    final date = dates.formatFullDate(day);
    final editable = onTap != null;
    final background = switch ((editable, value)) {
      (true, null) => colors.surfaceContainerHigh,
      (true, _) => colors.secondaryContainer,
      (false, null) => colors.surface,
      (false, _) => colors.surfaceContainerHigh,
    };
    final description = value == null ? '未記録' : '$value 回';
    return Semantics(
      label: editable ? '$date、$description' : '$date、$description、入力不可',
      button: editable,
      onTap: onTap,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: editable
                ? BorderSide(
                    color: today ? colors.primary : colors.outlineVariant,
                  )
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            excludeFromSemantics: true,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      dates.formatDecimal(day.day),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: editable || value != null
                            ? colors.onSurface
                            : colors.outline,
                        fontWeight: today ? FontWeight.bold : null,
                      ),
                    ),
                    if (value != null)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$value 回',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: editable
                                ? colors.onSecondaryContainer
                                : colors.onSurface,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

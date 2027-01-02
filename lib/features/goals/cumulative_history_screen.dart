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

    return LayoutBuilder(
      builder: (context, constraints) {
        final listLayout =
            constraints.maxWidth < 48 * DateTime.daysPerWeek ||
            MediaQuery.textScalerOf(context).scale(14) > 20;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (listLayout)
              for (var day = 1; day <= days; day++) _cell(day, listLayout: true)
            else
              Table(
                children: [
                  TableRow(
                    children: [
                      for (
                        var column = 0;
                        column < DateTime.daysPerWeek;
                        column++
                      )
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
                        for (
                          var column = 0;
                          column < DateTime.daysPerWeek;
                          column++
                        )
                          if (week * DateTime.daysPerWeek + column - leading + 1
                              case final day when day >= 1 && day <= days)
                            _cell(day, listLayout: false)
                          else
                            const SizedBox.shrink(),
                      ],
                    ),
                ],
              ),
            const SizedBox(height: 12),
            const Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                _CalendarLegend(Icons.check, '記録済み'),
                _CalendarLegend(Icons.add, '未記録'),
                _CalendarLegend(Icons.remove, '入力不可'),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _cell(int dayOfMonth, {required bool listLayout}) {
    final day = DateTime.utc(month.year, month.month, dayOfMonth);
    final count = counts[day];
    final inPeriod = !day.isBefore(start) && !day.isAfter(end);
    return _CalendarDay(
      day: day,
      count: count,
      today: day == today,
      listLayout: listLayout,
      onTap: inPeriod && onEdit != null ? () => onEdit!(day, count) : null,
    );
  }
}

class _CalendarLegend extends StatelessWidget {
  const _CalendarLegend(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(icon, size: 16), const SizedBox(width: 4), Text(label)],
  );
}

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.day,
    required this.count,
    required this.today,
    required this.listLayout,
    required this.onTap,
  });

  final DateTime day;
  final int? count;
  final bool today;
  final bool listLayout;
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
      (true, null) => colors.surface,
      (true, _) => colors.secondaryContainer,
      (false, _) => colors.surfaceContainerHigh,
    };
    final border = today
        ? Border.all(color: colors.primary, width: 2)
        : editable
        ? Border.all(color: colors.outlineVariant)
        : null;
    final description = [
      date,
      if (today) '今日',
      if (value != null) '記録済み、$value 回' else '未記録',
      if (!editable) '入力不可' else if (value == null) '追加' else '編集',
    ].join('、');
    final dateStyle = theme.textTheme.labelMedium?.copyWith(
      color: editable || value != null
          ? colors.onSurface
          : colors.onSurfaceVariant,
      fontWeight: today ? FontWeight.bold : null,
    );
    final icon = Icon(
      !editable
          ? Icons.remove
          : value == null
          ? Icons.add
          : Icons.check,
      color: editable ? colors.primary : colors.onSurfaceVariant,
      size: 14,
    );
    final number = value == null
        ? null
        : Text('$value 回', style: theme.textTheme.labelSmall);
    final todayLabel = Text(
      '今日',
      style: theme.textTheme.labelSmall?.copyWith(color: colors.primary),
    );
    return Semantics(
      label: description,
      button: editable,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          excludeFromSemantics: true,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Ink(
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(8),
                border: border,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: listLayout ? 48 : 62),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    // Ink already insets its child by the border width.
                    horizontal: listLayout ? 14 - (border?.top.width ?? 0) : 2,
                    vertical: 4,
                  ),
                  child: listLayout
                      ? Row(
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    dates.formatMediumDate(day),
                                    style: dateStyle,
                                  ),
                                  if (today) todayLabel,
                                  ?number,
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            icon,
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              dates.formatDecimal(day.day),
                              style: dateStyle,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                icon,
                                if (number != null)
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: number,
                                    ),
                                  ),
                              ],
                            ),
                            if (today) todayLabel,
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

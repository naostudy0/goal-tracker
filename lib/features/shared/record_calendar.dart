import 'package:material_ui/material_ui.dart';

class CalendarDayMark {
  const CalendarDayMark({
    required this.label,
    required this.icon,
    this.text,
    this.recorded = false,
    this.highlighted = false,
  });

  final String label;
  final IconData icon;
  final String? text;
  final bool recorded;
  final bool highlighted;
}

class RecordCalendar extends StatefulWidget {
  const RecordCalendar({
    super.key,
    required this.today,
    required this.firstDay,
    required this.lastDay,
    this.initialDay,
    required this.legend,
    required this.markForDay,
    required this.canEdit,
    required this.onEdit,
  });

  final DateTime today;
  final DateTime firstDay;
  final DateTime lastDay;
  final DateTime? initialDay;
  final List<CalendarLegend> legend;
  final CalendarDayMark Function(DateTime day, bool editable) markForDay;
  final bool Function(DateTime day) canEdit;
  final ValueChanged<DateTime> onEdit;

  @override
  State<RecordCalendar> createState() => _RecordCalendarState();
}

class _RecordCalendarState extends State<RecordCalendar> {
  DateTime? _selectedMonth;

  @override
  Widget build(BuildContext context) {
    final firstMonth = _monthStart(widget.firstDay);
    final lastMonth = widget.lastDay.isBefore(widget.firstDay)
        ? firstMonth
        : _monthStart(widget.lastDay);
    var month =
        _selectedMonth ?? _monthStart(widget.initialDay ?? widget.lastDay);
    if (month.isBefore(firstMonth)) month = firstMonth;
    if (month.isAfter(lastMonth)) month = lastMonth;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: '前の月',
              onPressed: month.isAfter(firstMonth)
                  ? () =>
                        setState(() => _selectedMonth = _monthStart(month, -1))
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                MaterialLocalizations.of(context).formatMonthYear(month),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            IconButton(
              tooltip: '次の月',
              onPressed: month.isBefore(lastMonth)
                  ? () => setState(() => _selectedMonth = _monthStart(month, 1))
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        _CalendarMonth(
          month: month,
          legend: widget.legend,
          cell: (day, listLayout) {
            final editable = widget.canEdit(day);
            return _CalendarDay(
              day: day,
              mark: widget.markForDay(day, editable),
              today: day == widget.today,
              listLayout: listLayout,
              onTap: editable ? () => widget.onEdit(day) : null,
            );
          },
        ),
      ],
    );
  }
}

DateTime _monthStart(DateTime day, [int offset = 0]) =>
    DateTime.utc(day.year, day.month + offset);

class _CalendarMonth extends StatelessWidget {
  const _CalendarMonth({
    required this.month,
    required this.legend,
    required this.cell,
  });

  final DateTime month;
  final List<CalendarLegend> legend;
  final Widget Function(DateTime day, bool listLayout) cell;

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
            Wrap(spacing: 16, runSpacing: 4, children: legend),
          ],
        );
      },
    );
  }

  Widget _cell(int day, {required bool listLayout}) =>
      cell(DateTime.utc(month.year, month.month, day), listLayout);
}

class CalendarLegend extends StatelessWidget {
  const CalendarLegend(this.icon, this.label, {super.key});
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
    required this.mark,
    required this.today,
    required this.listLayout,
    required this.onTap,
  });

  final DateTime day;
  final CalendarDayMark mark;
  final bool today;
  final bool listLayout;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dates = MaterialLocalizations.of(context);
    final date = dates.formatFullDate(day);
    final editable = onTap != null;
    final background = switch ((editable, mark.highlighted)) {
      (false, _) => colors.surfaceContainerHigh,
      (true, true) => colors.secondaryContainer,
      (true, false) => colors.surface,
    };
    final description = [
      date,
      if (today) '今日',
      mark.label,
      if (!editable) '入力不可' else if (mark.recorded) '編集' else '追加',
    ].join('、');
    final dateStyle = theme.textTheme.labelMedium?.copyWith(
      color: editable || mark.recorded
          ? colors.onSurface
          : colors.onSurfaceVariant,
      fontWeight: today ? FontWeight.bold : null,
    );
    final icon = Icon(
      mark.icon,
      color: editable ? colors.primary : colors.onSurfaceVariant,
      size: 14,
    );
    final number = mark.text == null
        ? null
        : Text(mark.text!, style: theme.textTheme.labelSmall);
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
                border: today
                    ? Border.all(color: colors.primary, width: 2)
                    : editable
                    ? Border.all(color: colors.outlineVariant)
                    : null,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: listLayout ? 48 : 62),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: listLayout ? 12 : 2,
                    vertical: 4,
                  ),
                  child: listLayout
                      ? Row(
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: 8,
                                children: [
                                  Text(
                                    dates.formatMediumDate(day),
                                    style: dateStyle,
                                  ),
                                  if (today) todayLabel,
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            icon,
                            if (number != null) ...[
                              const SizedBox(width: 4),
                              Flexible(child: number),
                            ],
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

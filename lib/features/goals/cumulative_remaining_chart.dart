import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/cumulative_goal.dart';

class CumulativeRemainingChart extends StatefulWidget {
  const CumulativeRemainingChart({
    super.key,
    required this.goal,
    required this.referenceDay,
    this.dailyCounts,
  });

  final CumulativeGoal goal;
  final DateTime referenceDay;
  final Map<DateTime, int>? dailyCounts;

  @override
  State<CumulativeRemainingChart> createState() =>
      _CumulativeRemainingChartState();
}

class _CumulativeRemainingChartState extends State<CumulativeRemainingChart> {
  final _visibility = <int, bool>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final saved = PageStorage.maybeOf(context)?.readState(context);
    if (saved is Map<int, bool>) _visibility.addAll(saved);
  }

  void _setVisible(int revision, bool visible) {
    setState(() => _visibility[revision] = visible);
    PageStorage.maybeOf(context)
        ?.writeState(context, Map<int, bool>.unmodifiable(_visibility));
  }

  @override
  Widget build(BuildContext context) {
    final goal = widget.goal;
    final history = goal.remainingHistoryOn(
      widget.referenceDay,
      dailyCounts: widget.dailyCounts,
    );
    if (history == null) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final lastPoint = history.actual.last;
    final idealRemaining = history.idealRemaining;
    final revisions = goal.revisions
        .where((version) => !version.effectiveOn.isAfter(widget.referenceDay))
        .toList();
    final current = revisions.length - 1;
    final plans = revisions
        .map((revision) => revision.plannedDaysFrom(goal.startsOn))
        .toList();
    final maxDays = plans.whereType<int>().fold(
      lastPoint.elapsedDays,
      math.max,
    );
    final maxTarget = revisions
        .map((revision) => revision.target)
        .reduce(math.max);
    final lastDate = goal.startsOn.add(Duration(days: maxDays - 1));
    final lastDateLabel = lastDate == revisions.last.endsOn
        ? '期限'
        : lastDate == history.through
        ? '集計日'
        : '表示範囲';
    bool visible(int index) => _visibility[index] ?? index == current;
    final actualLine = LineChartBarData(
      color: scheme.primary,
      barWidth: 3,
      dotData: const FlDotData(show: false),
      isStepLineChart: true,
      lineChartStepData: const LineChartStepData(
        stepDirection: LineChartStepData.stepDirectionForward,
      ),
      spots: [
        for (final point in history.actual)
          FlSpot(point.elapsedDays.toDouble(), point.remaining.toDouble()),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('残り回数（0〜$maxTarget 回）'),
        const SizedBox(height: 8),
        ExcludeSemantics(
          child: SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: maxDays.toDouble(),
                minY: 0,
                maxY: maxTarget.toDouble(),
                titlesData: const FlTitlesData(show: false),
                lineTouchData: const LineTouchData(enabled: false),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: maxTarget / 2,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: scheme.outlineVariant, strokeWidth: 1),
                ),
                lineBarsData: [
                  actualLine,
                  for (var i = 0; i < plans.length; i++)
                    if (visible(i) && plans[i] != null)
                      LineChartBarData(
                        color: i == current
                            ? scheme.tertiary
                            : scheme.secondary,
                        barWidth: 2,
                        dashArray: _dashPattern(i),
                        dotData: const FlDotData(show: false),
                        spots: [
                          FlSpot(0, revisions[i].target.toDouble()),
                          FlSpot(plans[i]!.toDouble(), 0),
                        ],
                      ),
                ],
              ),
              duration: Duration.zero,
            ),
          ),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 4,
          children: [
            Text('開始 ${localizations.formatCompactDate(goal.startsOn)}'),
            if (history.plannedDays != null || lastDate != goal.startsOn)
              Text(
                '$lastDateLabel '
                '${localizations.formatCompactDate(lastDate)}',
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text('実績（実線） 残り ${lastPoint.remaining} 回'),
        if (idealRemaining != null && visible(current))
          Text('理想（破線） 残り ${_formatCount(idealRemaining)} 回'),
        if (revisions.length > 1) ...[
          const SizedBox(height: 16),
          const Text('目標条件の履歴'),
          for (var i = revisions.length - 1; i >= 0; i--)
            _RevisionRow(
              revision: revisions[i],
              number: i + 1,
              current: i == current,
              visible: visible(i),
              pattern: _dashPattern(i),
              onChanged: (selected) => _setVisible(i, selected ?? false),
            ),
        ],
      ],
    );
  }

  String _formatCount(double count) => count == count.truncate()
      ? count.toStringAsFixed(0)
      : count.toStringAsFixed(1);

  List<int> _dashPattern(int index) => [6 + (index % 5) * 3, 4 + (index % 3)];
}

class _RevisionRow extends StatelessWidget {
  const _RevisionRow({
    required this.revision,
    required this.number,
    required this.current,
    required this.visible,
    required this.pattern,
    required this.onChanged,
  });

  final CumulativeRevision revision;
  final int number;
  final bool current;
  final bool visible;
  final List<int> pattern;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final deadline = revision.endsOn;
    final title = Text('第$number版${current ? '（現在）' : ''} ${revision.target}回');
    final subtitle = Text(
      '${localizations.formatCompactDate(revision.effectiveOn)}から\n'
      '${deadline == null ? '期限なし' : '期限 ${localizations.formatCompactDate(deadline)}'}',
    );
    if (deadline == null) {
      return ListTile(
        contentPadding: EdgeInsets.zero,
        title: title,
        subtitle: subtitle,
        isThreeLine: true,
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      title: title,
      subtitle: subtitle,
      isThreeLine: true,
      value: visible,
      selected: visible,
      onChanged: onChanged,
      secondary: SizedBox(
        width: 22,
        height: 20,
        child: CustomPaint(
          painter: _IdealLineKey(
            color: current ? scheme.tertiary : scheme.secondary,
            pattern: pattern,
          ),
        ),
      ),
    );
  }
}

class _IdealLineKey extends CustomPainter {
  const _IdealLineKey({required this.color, required this.pattern});

  final Color color;
  final List<int> pattern;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += pattern[0] + pattern[1]) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(size.width, x + pattern[0]), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_IdealLineKey oldDelegate) =>
      color != oldDelegate.color ||
      pattern[0] != oldDelegate.pattern[0] ||
      pattern[1] != oldDelegate.pattern[1];
}

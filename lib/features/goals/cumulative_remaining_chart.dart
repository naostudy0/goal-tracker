import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/cumulative_goal.dart';

class CumulativeRemainingChart extends StatelessWidget {
  const CumulativeRemainingChart({
    super.key,
    required this.goal,
    required this.referenceDay,
  });

  final CumulativeGoal goal;
  final DateTime referenceDay;

  @override
  Widget build(BuildContext context) {
    final history = goal.remainingHistoryOn(referenceDay);
    if (history == null) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final lastPoint = history.actual.last;
    final plannedDays = history.plannedDays;
    final idealRemaining = history.idealRemaining;
    final lastDate = goal.endsOn ?? history.through;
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
        Text('残り回数（0〜${goal.target} 回）'),
        const SizedBox(height: 8),
        ExcludeSemantics(
          child: SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: (plannedDays ?? lastPoint.elapsedDays).toDouble(),
                minY: 0,
                maxY: goal.target.toDouble(),
                titlesData: const FlTitlesData(show: false),
                lineTouchData: const LineTouchData(enabled: false),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: goal.target / 2,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: scheme.outlineVariant, strokeWidth: 1),
                ),
                lineBarsData: [
                  actualLine,
                  if (plannedDays != null)
                    LineChartBarData(
                      color: scheme.tertiary,
                      barWidth: 2,
                      dashArray: const [6, 4],
                      dotData: const FlDotData(show: false),
                      spots: [
                        FlSpot(0, goal.target.toDouble()),
                        FlSpot(plannedDays.toDouble(), 0),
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
            if (plannedDays != null || lastDate != goal.startsOn)
              Text(
                '${plannedDays == null ? '集計日' : '期限'} '
                '${localizations.formatCompactDate(lastDate)}',
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text('実績（実線） 残り ${lastPoint.remaining} 回'),
        if (idealRemaining != null)
          Text('理想（破線） 残り ${_formatCount(idealRemaining)} 回'),
      ],
    );
  }

  String _formatCount(double count) => count == count.truncate()
      ? count.toStringAsFixed(0)
      : count.toStringAsFixed(1);
}

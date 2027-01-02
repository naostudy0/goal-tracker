import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/calendar_day.dart';
import '../../domain/goal_library.dart';
import 'goal_actions_menu.dart';

class GoalLibraryView extends StatelessWidget {
  const GoalLibraryView({
    super.key,
    required this.entries,
    required this.busy,
    required this.run,
    required this.repository,
    required this.today,
    required this.year,
    required this.changeYear,
    required this.onChanged,
    required this.openDetail,
    required this.summary,
  });

  final List<GoalListEntry> entries;
  final ValueListenable<bool> busy;
  final Future<void> Function(Future<void> Function()) run;
  final GoalLibrary repository;
  final DateTime Function() today;
  final int year;
  final ValueChanged<int> changeYear;
  final VoidCallback onChanged;
  final ValueChanged<GoalKey> openDetail;
  final String? Function(GoalListEntry) summary;

  @override
  Widget build(BuildContext context) {
    final visible = entries.where((entry) => entry.overlapsYear(year)).toList();
    final dates = MaterialLocalizations.of(context);
    final day = calendarDay(today());
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: visible.isEmpty ? 2 : visible.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Row(
            children: [
              IconButton(
                tooltip: '前年',
                onPressed: busy.value ? null : () => changeYear(year - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  '$year年',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: '翌年',
                onPressed: busy.value ? null : () => changeYear(year + 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          );
        }
        if (visible.isEmpty) return const Center(child: Text('この年の目標はありません。'));
        final entry = visible[index - 1];
        final end = entry.lastDay;
        return Card(
          key: ValueKey(entry.key),
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(entry.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.key.kind.label),
                if (summary(entry) case final value?) Text(value),
                Text(
                  '${dates.formatCompactDate(entry.startsOn)}〜'
                  '${end == null ? '' : dates.formatCompactDate(end)}',
                ),
                if (entry.closedOn != null)
                  const Text('終了済み')
                else if (end != null && day.isAfter(end))
                  const Text('期限を過ぎました。'),
              ],
            ),
            onTap: busy.value ? null : () => openDetail(entry.key),
            trailing: GoalActionsMenu(
              entry: entry,
              repository: repository,
              today: today,
              onChanged: onChanged,
              busy: busy,
              run: run,
            ),
          ),
        );
      },
    );
  }
}

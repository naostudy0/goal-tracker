import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/cumulative_goal.dart';
import '../../domain/cumulative_goal_repository.dart';
import 'cumulative_remaining_chart.dart';
import 'contribution_editor.dart';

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
  late Future<List<SavedContribution>> _history = widget.repository.loadHistory(
    widget.savedGoal.id,
  );

  void _reload() {
    final pending = widget.repository.loadHistory(widget.savedGoal.id);
    setState(() {
      _history = pending;
    });
  }

  Future<void> _edit([SavedContribution? entry]) async {
    final changed = await showContributionEditor(
      context,
      repository: widget.repository,
      savedGoal: widget.savedGoal,
      today: widget.today,
      pickDay: true,
      savedContribution: entry,
    );
    if (mounted && changed == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final goal = widget.savedGoal.goal;
    final closedOn = widget.closedOn;
    return Scaffold(
      appBar: AppBar(title: const Text('記録履歴')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Text(
                  goal.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              Expanded(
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
                            TextButton(
                              onPressed: _reload,
                              child: const Text('やり直す'),
                            ),
                          ],
                        ),
                      );
                    }
                    final entries = snapshot.data!;
                    final chartGoal = CumulativeGoal(
                      name: goal.name,
                      target: goal.target,
                      startsOn: goal.startsOn,
                      endsOn: goal.endsOn,
                      revisions: goal.revisions,
                      contributions: entries.map((entry) => entry.contribution),
                    );
                    final localizations = MaterialLocalizations.of(context);
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      itemCount: entries.isEmpty ? 2 : entries.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return ValueListenableBuilder(
                            valueListenable: widget.referenceDay,
                            builder: (context, today, _) {
                              var day = lastRecordableDay(chartGoal, today);
                              if (closedOn != null && closedOn.isBefore(day)) {
                                day = closedOn;
                              }
                              if (day.isBefore(chartGoal.startsOn)) {
                                return const SizedBox.shrink();
                              }
                              return ExpansionTile(
                                key: const PageStorageKey('history-chart'),
                                title: const Text('残り回数のグラフ'),
                                maintainState: true,
                                children: [
                                  CumulativeRemainingChart(
                                    key: const PageStorageKey(
                                      'ideal-line-visibility',
                                    ),
                                    goal: chartGoal,
                                    referenceDay: day,
                                  ),
                                ],
                              );
                            },
                          );
                        }
                        if (entries.isEmpty) {
                          return const Center(child: Text('まだ記録がありません。'));
                        }
                        final entry = entries[index - 1];
                        return ListTile(
                          title: Text(
                            localizations.formatFullDate(
                              entry.contribution.day,
                            ),
                          ),
                          subtitle: Text('${entry.contribution.count} 回'),
                          trailing: closedOn != null
                              ? null
                              : const Icon(Icons.chevron_right),
                          onTap: closedOn != null ? null : () => _edit(entry),
                        );
                      },
                    );
                  },
                ),
              ),
              if (closedOn == null)
                ValueListenableBuilder(
                  valueListenable: widget.referenceDay,
                  builder: (context, day, _) {
                    if (lastRecordableDay(goal, day).isBefore(goal.startsOn)) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      child: SafeArea(
                        top: false,
                        child: FilledButton.icon(
                          onPressed: _edit,
                          icon: const Icon(Icons.add),
                          label: const Text('記録を追加'),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

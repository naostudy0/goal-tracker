import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/calendar_day.dart';
import '../../domain/manual_goal.dart';
import '../../domain/manual_goal_repository.dart';
import '../goals/dated_entry_dialog.dart';
import '../goals/record_input_sheet.dart';
import '../goals/goal_setup_dialog.dart';
import '../goals/home_goal_card.dart';

Future<bool?> showManualGoalSetup(
  BuildContext context,
  ManualGoalRepository repository,
  DateTime Function() today,
) => showDialog<bool>(
  context: context,
  barrierDismissible: false,
  builder: (_) => GoalSetupDialog(
    title: '手動達成の目標を作る',
    today: today,
    save: (name, start, end) async {
      await repository.create(
        ManualGoal(name: name, startsOn: start, endsOn: end),
      );
    },
  ),
);

Future<bool?> showManualActivity(
  BuildContext context, {
  required SavedManualGoal goal,
  required ManualGoalRepository repository,
  required DateTime Function() today,
  VoidCallback? onAdditional,
  SavedManualActivity? entry,
}) => showRecordInputSheet(
  context,
  (_) => _ManualActivityDialog(
    savedGoal: goal,
    repository: repository,
    today: today,
    entry: entry,
    onAdditional: onAdditional,
  ),
);

class ManualGoalCard extends StatelessWidget {
  const ManualGoalCard({
    super.key,
    required this.goal,
    required this.day,
    required this.onRecord,
    required this.onOpen,
  });

  final ManualGoal goal;
  final DateTime day;
  final VoidCallback onRecord;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final progress = goal.progressOn(day);
    return HomeGoalCard(
      name: goal.name,
      action: '活動を記録',
      onRecord: onRecord,
      onOpen: onOpen,
      summary: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ManualStatus(goal: goal, day: day),
          if (progress.latestActivity case final activity?)
            Text(
              '直近 ${MaterialLocalizations.of(context).formatCompactDate(activity.day)}\n'
              '${_activityText(activity)}',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}

class ManualGoalScreen extends StatefulWidget {
  const ManualGoalScreen({
    super.key,
    required this.goalId,
    required this.repository,
    required this.today,
    required this.referenceDay,
    this.readOnly = false,
    this.menu,
    this.extras,
    this.onChanged,
    this.onAdditional,
  });

  final int goalId;
  final ManualGoalRepository repository;
  final DateTime Function() today;
  final ValueListenable<DateTime> referenceDay;
  final bool readOnly;
  final Widget? menu;
  final Widget? extras;
  final VoidCallback? onChanged;
  final VoidCallback? onAdditional;

  @override
  State<ManualGoalScreen> createState() => _ManualGoalScreenState();
}

class _ManualGoalScreenState extends State<ManualGoalScreen> {
  late var _data = _load();
  bool _busy = false;

  Future<(SavedManualGoal, List<SavedManualActivity>)> _load() async => (
    await widget.repository.load(widget.goalId),
    await widget.repository.loadHistory(widget.goalId),
  );

  void _refresh() {
    final pending = _load();
    setState(() {
      _data = pending;
    });
    widget.onChanged?.call();
  }

  Future<void> _edit(SavedManualGoal goal, [SavedManualActivity? entry]) async {
    final saved = await showManualActivity(
      context,
      goal: goal,
      repository: widget.repository,
      today: widget.today,
      entry: entry,
      onAdditional: widget.onAdditional,
    );
    if (mounted && saved == true) _refresh();
  }

  Future<void> _changeAchievement(ManualGoal goal) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DatedEntryDialog(
        title: '達成日を指定',
        today: widget.today,
        firstDate: goal.startsOn,
        lastDate: goal.lastRecordableDay,
        initialDate: goal.achievedOn,
        fields: (_) => const [],
        save: (day) => widget.repository.setAchievement(
          goalId: widget.goalId,
          day: day,
          today: widget.today(),
        ),
      ),
    );
    if (mounted && saved == true) _refresh();
  }

  Future<void> _confirmAction({
    required String title,
    required String action,
    required Future<void> Function() save,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
      await save();
      if (mounted) _refresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('更新できませんでした。もう一度お試しください。')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.referenceDay,
    builder: (context, _) => _buildScreen(context),
  );

  Widget _buildScreen(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(title: const Text('活動の履歴'), actions: [?widget.menu]),
      body: FutureBuilder(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: _refresh,
                child: const Text('読み込みをやり直す'),
              ),
            );
          }
          final (saved, entries) = snapshot.data!;
          final goal = saved.goal;
          final today = widget.referenceDay.value;
          final canRecord = !goal
              .lastRecordableDay(today)
              .isBefore(goal.startsOn);
          final localizations = MaterialLocalizations.of(context);
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    _ManualStatus(goal: goal, day: today),
                    ?widget.extras,
                    Wrap(
                      spacing: 8,
                      children: [
                        if (!widget.readOnly && canRecord) ...[
                          FilledButton(
                            onPressed: _busy ? null : () => _edit(saved),
                            child: const Text('活動を記録'),
                          ),
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => _changeAchievement(goal),
                            child: Text(
                              goal.achievedOn == null ? '達成日を指定' : '達成日を変更',
                            ),
                          ),
                        ],
                        if (!widget.readOnly && goal.achievedOn != null)
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => _confirmAction(
                                    title: '達成を取り消しますか？',
                                    action: '達成を取り消す',
                                    save: () =>
                                        widget.repository.setAchievement(
                                          goalId: widget.goalId,
                                          day: null,
                                          today: widget.today(),
                                        ),
                                  ),
                            child: const Text('達成を取り消す'),
                          ),
                      ],
                    ),
                    if (entries.isEmpty) const Text('まだ活動の記録がありません。'),
                  ],
                );
              }
              final entry = entries[index - 1];
              return ListTile(
                title: Text(localizations.formatFullDate(entry.activity.day)),
                subtitle: Text(_activityText(entry.activity)),
                onTap: _busy || widget.readOnly
                    ? null
                    : () => _edit(saved, entry),
                trailing: widget.readOnly
                    ? null
                    : IconButton(
                        tooltip: '活動を削除',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: _busy
                            ? null
                            : () => _confirmAction(
                                title: 'この活動を削除しますか？',
                                action: '削除する',
                                save: () => widget.repository.deleteActivity(
                                  goalId: widget.goalId,
                                  activityId: entry.id,
                                ),
                              ),
                      ),
              );
            },
          );
        },
      ),
    ),
  );
}

class _ManualStatus extends StatelessWidget {
  const _ManualStatus({required this.goal, required this.day});
  final ManualGoal goal;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final progress = goal.progressOn(day);
    final localizations = MaterialLocalizations.of(context);
    final beforeStart = calendarDay(day).isBefore(goal.startsOn);
    final deadline = goal.endsOn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (deadline != null)
          Text('期限 ${localizations.formatCompactDate(deadline)}'),
        if (beforeStart)
          const Text('目標の開始前です。')
        else if (progress.achievedOn case final date?)
          Text('達成済み ${localizations.formatCompactDate(date)}')
        else
          const Text('未達成'),
      ],
    );
  }
}

String _activityText(ManualActivity activity) => [
  if (activity.studyMinutes case final minutes?) '学習 $minutes分',
  if (activity.conversationMinutes case final minutes?) '会話 $minutes分',
  ?activity.reflection,
].join('\n');

class _ManualActivityDialog extends StatefulWidget {
  const _ManualActivityDialog({
    required this.savedGoal,
    required this.repository,
    required this.today,
    required this.entry,
    this.onAdditional,
  });
  final VoidCallback? onAdditional;
  final SavedManualGoal savedGoal;
  final ManualGoalRepository repository;
  final DateTime Function() today;
  final SavedManualActivity? entry;

  @override
  State<_ManualActivityDialog> createState() => _ManualActivityDialogState();
}

class _ManualActivityDialogState extends State<_ManualActivityDialog> {
  late final _study = TextEditingController(
    text: widget.entry?.activity.studyMinutes?.toString(),
  );
  late final _conversation = TextEditingController(
    text: widget.entry?.activity.conversationMinutes?.toString(),
  );
  late final _reflection = TextEditingController(
    text: widget.entry?.activity.reflection,
  );

  @override
  void dispose() {
    _study.dispose();
    _conversation.dispose();
    _reflection.dispose();
    super.dispose();
  }

  String? _validateMinutes(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    final minutes = int.tryParse(text);
    return minutes == null || minutes < 0 || !RegExp(r'^[0-9]+$').hasMatch(text)
        ? '0以上の整数を入力してください。'
        : null;
  }

  @override
  Widget build(BuildContext context) => DatedEntryDialog(
    goalName: widget.savedGoal.goal.name,
    inSheet: true,
    onAdditional: widget.onAdditional,
    title: widget.entry == null ? '活動を記録' : '活動を訂正',
    today: widget.today,
    firstDate: widget.savedGoal.goal.startsOn,
    lastDate: widget.savedGoal.goal.lastRecordableDay,
    initialDate: widget.entry?.activity.day,
    fields: (saving) => [
      TextFormField(
        controller: _study,
        enabled: !saving,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: '学習時間（分）'),
        validator: _validateMinutes,
      ),
      TextFormField(
        controller: _conversation,
        enabled: !saving,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: '会話時間（分）'),
        validator: _validateMinutes,
      ),
      TextFormField(
        controller: _reflection,
        enabled: !saving,
        decoration: const InputDecoration(labelText: '振り返り'),
        minLines: 2,
        maxLines: 5,
        validator: (value) =>
            (value ?? '').trim().isEmpty &&
                _study.text.trim().isEmpty &&
                _conversation.text.trim().isEmpty
            ? '時間か振り返りを入力してください。'
            : null,
      ),
    ],
    save: (day) => widget.repository.saveActivity(
      goalId: widget.savedGoal.id,
      activityId: widget.entry?.id,
      activity: ManualActivity(
        day: day,
        studyMinutes: int.tryParse(_study.text.trim()),
        conversationMinutes: int.tryParse(_conversation.text.trim()),
        reflection: _reflection.text,
      ),
      today: widget.today(),
    ),
  );
}

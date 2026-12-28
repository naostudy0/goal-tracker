import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/backup/backup_files.dart';
import '../../domain/cumulative_goal.dart';
import '../../domain/cumulative_goal_repository.dart';
import '../backup/cumulative_backup_screen.dart';
import 'contribution_editor.dart';
import 'cumulative_history_screen.dart';
import 'cumulative_remaining_chart.dart';

class CumulativeGoalScreen extends StatefulWidget {
  const CumulativeGoalScreen({
    super.key,
    required this.repository,
    required this.today,
    required this.backupFiles,
  });

  final CumulativeGoalRepository repository;
  final DateTime Function() today;
  final BackupFiles backupFiles;

  @override
  State<CumulativeGoalScreen> createState() => _CumulativeGoalScreenState();
}

class _CumulativeGoalScreenState extends State<CumulativeGoalScreen> {
  late Future<List<SavedCumulativeGoal>> _goals = widget.repository.loadAll();
  late final AppLifecycleListener _lifecycle;
  late Timer _midnightTimer;
  late final _referenceDay = ValueNotifier(calendarDay(widget.today()));

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _reload);
    _updateDayAndScheduleRefresh();
  }

  @override
  void dispose() {
    _midnightTimer.cancel();
    _referenceDay.dispose();
    _lifecycle.dispose();
    super.dispose();
  }

  void _updateDayAndScheduleRefresh() {
    final now = widget.today();
    _referenceDay.value = calendarDay(now);
    final nextMidnight = now.isUtc
        ? DateTime.utc(now.year, now.month, now.day + 1)
        : DateTime(now.year, now.month, now.day + 1);
    _midnightTimer = Timer(
      nextMidnight.difference(now),
      () => setState(_updateDayAndScheduleRefresh),
    );
  }

  void _reload() {
    final pending = widget.repository.loadAll();
    _midnightTimer.cancel();
    setState(() {
      _goals = pending;
      _updateDayAndScheduleRefresh();
    });
  }

  Future<void> _openGoalForm({SavedCumulativeGoal? savedGoal}) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _GoalForm(
        repository: widget.repository,
        today: widget.today,
        savedGoal: savedGoal,
      ),
    );
    if (mounted && saved == true) _reload();
  }

  Future<void> _record(SavedCumulativeGoal goal) async {
    final saved = await showContributionEditor(
      context,
      repository: widget.repository,
      savedGoal: goal,
      today: widget.today,
    );
    if (mounted && saved == true) _reload();
  }

  Future<void> _openHistory(SavedCumulativeGoal goal) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => CumulativeHistoryScreen(
          repository: widget.repository,
          savedGoal: goal,
          today: widget.today,
          referenceDay: _referenceDay,
        ),
      ),
    );
    if (mounted) _reload();
  }

  Future<void> _openBackup() async {
    final restored = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => CumulativeBackupScreen(
          repository: widget.repository,
          files: widget.backupFiles,
        ),
      ),
    );
    if (mounted && restored == true) _reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('ホーム'),
      actions: [
        IconButton(
          onPressed: _openBackup,
          tooltip: 'バックアップ',
          icon: const Icon(Icons.save_alt),
        ),
      ],
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: FutureBuilder<List<SavedCumulativeGoal>>(
          future: _goals,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const CircularProgressIndicator();
            }
            if (snapshot.hasError) {
              return _message('目標を読み込めませんでした。', 'やり直す', _reload);
            }
            final goals = snapshot.data!;
            if (goals.isEmpty) {
              return _message(
                '目標を作って、取り組んだ回数を記録しましょう。',
                '最初の目標を作る',
                _openGoalForm,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: goals.length + 1,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton.icon(
                      onPressed: _openGoalForm,
                      icon: const Icon(Icons.add),
                      label: const Text('目標を追加'),
                    ),
                  );
                }

                final savedGoal = goals[index - 1];
                return _GoalCard(
                  savedGoal: savedGoal,
                  referenceDay: _referenceDay.value,
                  onRecord: () => _record(savedGoal),
                  onHistory: () => _openHistory(savedGoal),
                  onRevise: () => _openGoalForm(savedGoal: savedGoal),
                );
              },
            );
          },
        ),
      ),
    ),
  );

  Widget _message(String text, String action, VoidCallback onPressed) =>
      ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(20),
        children: [
          Text(text, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Center(
            child: FilledButton(onPressed: onPressed, child: Text(action)),
          ),
        ],
      );
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.savedGoal,
    required this.referenceDay,
    required this.onRecord,
    required this.onHistory,
    required this.onRevise,
  });

  final SavedCumulativeGoal savedGoal;
  final DateTime referenceDay;
  final VoidCallback onRecord;
  final VoidCallback onHistory;
  final VoidCallback onRevise;

  @override
  Widget build(BuildContext context) {
    final goal = savedGoal.goal;
    final progress = goal.progressOn(referenceDay);
    final active = goal.revisionOn(referenceDay) ?? goal.revisions.first;
    final deadline = active.endsOn;
    final recordingDeadline = goal.endsOn;
    final expired =
        recordingDeadline != null && referenceDay.isAfter(recordingDeadline);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(goal.name, style: Theme.of(context).textTheme.headlineSmall),
            if (deadline != null)
              Text(
                '期限 ${MaterialLocalizations.of(context).formatMediumDate(deadline)}',
              ),
            const SizedBox(height: 16),
            if (progress == null)
              const Text('目標の開始前です。')
            else ...[
              Text('${progress.total} / ${active.target} 回'),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: progress.ratio.clamp(0, 1).toDouble(),
                semanticsLabel: '達成率',
                semanticsValue: '${(progress.ratio * 100).toStringAsFixed(1)}%',
              ),
              const SizedBox(height: 8),
              Text('達成率 ${(progress.ratio * 100).toStringAsFixed(1)}%'),
              Text('残り ${progress.remaining} 回'),
              if (progress.remaining == 0) const Text('達成しました'),
              if (progress.dailyPace case final pace? when pace > 0)
                Text('目安は1日 $pace 回'),
              if (expired)
                const Text('期限を過ぎました。')
              else ...[
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: onRecord,
                  child: const Text('今日の回数を記録'),
                ),
              ],
              if (goal.canReviseOn(referenceDay))
                TextButton(onPressed: onRevise, child: const Text('目標条件を変更')),
              const SizedBox(height: 16),
              ExpansionTile(
                key: PageStorageKey(savedGoal.id),
                title: const Text('残り回数のグラフ'),
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.symmetric(horizontal: 4),
                children: [
                  CumulativeRemainingChart(
                    key: const PageStorageKey('ideal-line-visibility'),
                    goal: goal,
                    referenceDay: referenceDay,
                  ),
                ],
              ),
            ],
            TextButton(onPressed: onHistory, child: const Text('記録履歴')),
          ],
        ),
      ),
    );
  }
}

class _GoalForm extends StatefulWidget {
  const _GoalForm({
    required this.repository,
    required this.today,
    this.savedGoal,
  });

  final CumulativeGoalRepository repository;
  final DateTime Function() today;
  final SavedCumulativeGoal? savedGoal;
  bool get revising => savedGoal != null;

  @override
  State<_GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends State<_GoalForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  late final _count = TextEditingController(
    text: widget.revising ? widget.savedGoal!.goal.target.toString() : null,
  );
  late final DateTime _startsOn = calendarDay(widget.today());
  late DateTime? _deadline = widget.revising
      ? widget.savedGoal!.goal.endsOn
      : null;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _count.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final firstDay = widget.revising ? calendarDay(widget.today()) : _startsOn;
    final first = DateTime(firstDay.year, firstDay.month, firstDay.day);
    final deadline = _deadline;
    final last = DateTime(first.year + 20, 12, 31);
    final chosen = await showDatePicker(
      context: context,
      initialDate: deadline == null || calendarDay(deadline).isBefore(firstDay)
          ? first
          : deadline,
      firstDate: first,
      lastDate: deadline != null && deadline.isAfter(last) ? deadline : last,
    );
    if (mounted && chosen != null) setState(() => _deadline = chosen);
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final count = int.parse(_count.text);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (widget.savedGoal case final savedGoal?) {
        await widget.repository.revise(
          goalId: savedGoal.id,
          target: count,
          endsOn: _deadline,
          today: widget.today(),
        );
      } else {
        await widget.repository.create(
          CumulativeGoal(
            name: _name.text,
            target: count,
            startsOn: _startsOn,
            endsOn: _deadline,
          ),
        );
      }
    } on ArgumentError {
      _showError(
        widget.revising
            ? '期間内に変更し、期限は今日以降で記録が収まる日を選んでください。'
            : '目標の期間と入力内容を確認してください。',
      );
      return;
    } catch (_) {
      _showError('保存できませんでした。もう一度お試しください。');
      return;
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() {
      _saving = false;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      scrollable: true,
      title: Text(widget.revising ? '目標条件を変更' : '累積目標を作る'),
      content: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.savedGoal case final savedGoal?) ...[
              Text(savedGoal.goal.name),
              const SizedBox(height: 12),
            ] else
              TextFormField(
                controller: _name,
                enabled: !_saving,
                autofocus: true,
                decoration: const InputDecoration(labelText: '目標名'),
                validator: (text) =>
                    (text ?? '').trim().isEmpty ? '目標名を入力してください。' : null,
              ),
            TextFormField(
              controller: _count,
              enabled: !_saving,
              autofocus: widget.revising,
              decoration: const InputDecoration(
                labelText: '目標回数',
                suffixText: '回',
              ),
              keyboardType: TextInputType.number,
              validator: (text) => validateCount(text, minimum: 1),
            ),
            Wrap(
              children: [
                TextButton(
                  onPressed: _saving ? null : _pickDeadline,
                  child: Text(
                    _deadline == null
                        ? '期限を設定（任意）'
                        : MaterialLocalizations.of(context)
                              .formatMediumDate(_deadline!),
                  ),
                ),
                if (_deadline != null)
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () => setState(() => _deadline = null),
                    child: const Text('期限なしにする'),
                  ),
              ],
            ),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('キャンセル'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? '保存中…' : '保存'),
        ),
      ],
    ),
  );
}

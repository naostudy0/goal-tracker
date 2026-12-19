import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/backup/backup_files.dart';
import '../../domain/cumulative_goal.dart';
import '../../domain/cumulative_goal_repository.dart';
import '../backup/cumulative_backup_screen.dart';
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
  late DateTime _referenceDay;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _reload);
    _updateDayAndScheduleRefresh();
  }

  @override
  void dispose() {
    _midnightTimer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _updateDayAndScheduleRefresh() {
    final now = widget.today();
    _referenceDay = calendarDay(now);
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

  Future<void> _edit({SavedCumulativeGoal? savedGoal}) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _EntryDialog(
        savedGoal: savedGoal,
        repository: widget.repository,
        today: widget.today,
      ),
    );
    if (mounted && saved == true) _reload();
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
              return _message('目標を作って、取り組んだ回数を記録しましょう。', '最初の目標を作る', _edit);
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
                      onPressed: _edit,
                      icon: const Icon(Icons.add),
                      label: const Text('目標を追加'),
                    ),
                  );
                }

                final savedGoal = goals[index - 1];
                return _GoalCard(
                  savedGoal: savedGoal,
                  referenceDay: _referenceDay,
                  onRecord: () => _edit(savedGoal: savedGoal),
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
  });

  final SavedCumulativeGoal savedGoal;
  final DateTime referenceDay;
  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    final goal = savedGoal.goal;
    final progress = goal.progressOn(referenceDay);
    final deadline = goal.endsOn;
    final expired = deadline != null && referenceDay.isAfter(deadline);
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
              Text('${progress.total} / ${goal.target} 回'),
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
              const SizedBox(height: 16),
              ExpansionTile(
                key: PageStorageKey(savedGoal.id),
                title: const Text('残り回数のグラフ'),
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.symmetric(horizontal: 4),
                children: [
                  CumulativeRemainingChart(
                    goal: goal,
                    referenceDay: referenceDay,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EntryDialog extends StatefulWidget {
  const _EntryDialog({
    required this.savedGoal,
    required this.repository,
    required this.today,
  });

  final SavedCumulativeGoal? savedGoal;
  bool get creating => savedGoal == null;
  final CumulativeGoalRepository repository;
  final DateTime Function() today;

  @override
  State<_EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends State<_EntryDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _count = TextEditingController();
  late final DateTime _startsOn = calendarDay(widget.today());
  DateTime? _deadline;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _count.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final first = DateTime(_startsOn.year, _startsOn.month, _startsOn.day);
    final chosen = await showDatePicker(
      context: context,
      initialDate: _deadline ?? first,
      firstDate: first,
      lastDate: DateTime(first.year + 20, 12, 31),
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
      if (widget.creating) {
        await widget.repository.create(
          CumulativeGoal(
            name: _name.text,
            target: count,
            startsOn: _startsOn,
            endsOn: _deadline,
          ),
        );
      } else {
        await widget.repository.record(
          goalId: widget.savedGoal!.id,
          count: count,
          today: widget.today(),
        );
      }
    } on ArgumentError {
      _showError('目標の期間と入力内容を確認してください。');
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
      title: Text(widget.creating ? '累積目標を作る' : '今日の回数を記録'),
      content: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.savedGoal case final savedGoal?) ...[
              Text(savedGoal.goal.name),
              const SizedBox(height: 12),
            ],
            if (widget.creating)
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
              autofocus: !widget.creating,
              decoration: InputDecoration(
                labelText: widget.creating ? '目標回数' : '回数',
                suffixText: '回',
              ),
              keyboardType: TextInputType.number,
              validator: (text) {
                final input = text ?? '';
                final count = RegExp(r'^[0-9]+$').hasMatch(input)
                    ? int.tryParse(input)
                    : null;
                final min = widget.creating ? 1 : 0;
                if (count == null ||
                    count < min ||
                    count > CumulativeGoal.maxCount) {
                  return '$min〜999,999,999 の整数を入力してください。';
                }
                return null;
              },
            ),
            if (widget.creating)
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

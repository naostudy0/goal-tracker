import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/backup_files.dart';
import '../../data/backup/cumulative_backup_codec.dart';
import '../../domain/cumulative_goal.dart';
import '../../domain/cumulative_goal_repository.dart';

class CumulativeBackupScreen extends StatefulWidget {
  const CumulativeBackupScreen({
    super.key,
    required this.repository,
    required this.files,
  });

  final CumulativeGoalRepository repository;
  final BackupFiles files;

  @override
  State<CumulativeBackupScreen> createState() => _CumulativeBackupScreenState();
}

class _CumulativeBackupScreenState extends State<CumulativeBackupScreen> {
  static const _codec = CumulativeBackupCodec();
  static const _jsonMimeType = 'application/json';
  static const _restoreRequirement = '累積目標や毎日の習慣など、目標が1件もないときに復元できます。';
  late var _goals = _loadGoals();
  int? _selectedGoalId;
  bool _busy = false;
  String? _error;

  Future<(List<SavedCumulativeGoal>, bool?)> _loadGoals() async {
    final goals = await widget.repository.loadAll();
    if (goals.isNotEmpty) return (goals, false);

    try {
      return (goals, await widget.repository.canRestoreIntoEmpty());
    } catch (_) {
      return (goals, null);
    }
  }

  void _reload() {
    final pending = _loadGoals();
    setState(() {
      _goals = pending;
    });
  }

  Future<void> _run({
    required String failureMessage,
    required String timeoutMessage,
    required Future<void> Function() action,
  }) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on FormatException {
      if (mounted) setState(() => _error = failureMessage);
    } on PlatformException catch (error) {
      if (mounted) {
        setState(() {
          _error = switch (error.code) {
            'file_timeout' => timeoutMessage,
            'file_busy' => '前のファイル操作が終了するまで、少し待ってからやり直してください。',
            _ => failureMessage,
          };
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = failureMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export(CumulativeGoal goal) => _run(
    failureMessage: '書き出せませんでした。保存先に不完全なファイルが残っていないか確認してください。',
    timeoutMessage: '保存先から応答がありません。ファイルが残っていないか確認し、別の保存先を試してください。',
    action: () async {
      final saved = await widget.files.save(
        mimeType: _jsonMimeType,
        fileName: 'goal-tracker-backup.json',
        write: (write) => _codec.write(goal, write),
      );
      if (mounted && saved) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('バックアップを書き出しました。')));
      }
    },
  );

  Future<void> _import() => _run(
    failureMessage: '復元できませんでした。Goal Trackerのバックアップを選んでください。',
    timeoutMessage: 'ファイルの読み込みが時間内に終わりませんでした。保存場所を確認してやり直してください。',
    action: () async {
      final goal = await widget.files.open(
        mimeType: _jsonMimeType,
        read: _codec.read,
      );
      if (!mounted || goal == null) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('バックアップを復元しますか？'),
          content: Text('目標1件と記録${goal.contributions.length}件を復元します。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('復元する'),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
      if (!await widget.repository.restoreIntoEmpty(goal)) {
        if (mounted) {
          _reload();
          setState(() => _error = '既存の目標があるため復元できません。');
        }
        return;
      }
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context, true);
      messenger.showSnackBar(const SnackBar(content: Text('バックアップを復元しました。')));
    },
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(title: const Text('バックアップ')),
      body: FutureBuilder(
        future: _goals,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final (goals, canRestore) =
              snapshot.data ?? (const <SavedCumulativeGoal>[], false);
          final selected = goals.length == 1
              ? goals.single
              : goals.where((item) => item.id == _selectedGoalId).firstOrNull;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (snapshot.hasError) ...[
                const Text('目標を読み込めませんでした。'),
                TextButton(onPressed: _reload, child: const Text('やり直す')),
              ] else if (goals.isNotEmpty) ...[
                const Text('保存するJSONファイルには、目標名と記録が暗号化されずに含まれます。'),
                const SizedBox(height: 12),
                if (goals.length > 1)
                  DropdownButton<int>(
                    isExpanded: true,
                    hint: const Text('書き出す目標を選ぶ'),
                    value: selected?.id,
                    items: [
                      for (final item in goals)
                        DropdownMenuItem(
                          value: item.id,
                          child: Text(
                            '${item.goal.name}（${item.goal.target} 回）',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: _busy
                        ? null
                        : (value) => setState(() => _selectedGoalId = value),
                  ),
                FilledButton(
                  onPressed: _busy || selected == null
                      ? null
                      : () => _export(selected.goal),
                  child: const Text('バックアップを書き出す'),
                ),
                const Text(_restoreRequirement),
              ] else if (canRestore != true) ...[
                const Text('書き出せる累積目標がありません。'),
                const Text(_restoreRequirement),
                if (canRestore == null) ...[
                  const Text('復元できる状態か確認できませんでした。'),
                  TextButton(onPressed: _reload, child: const Text('やり直す')),
                ],
              ] else ...[
                const Text('Goal Trackerのバックアップから目標と記録を復元できます。'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _busy ? null : _import,
                  child: const Text('バックアップを選ぶ'),
                ),
              ],
              if (_busy)
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: Center(child: CircularProgressIndicator()),
                ),
              if (_error case final error?)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}

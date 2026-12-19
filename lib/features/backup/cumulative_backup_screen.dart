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
  late Future<CumulativeGoal?> _goal = widget.repository.load();
  bool _busy = false;
  String? _error;

  void _reload() {
    final pending = widget.repository.load();
    setState(() => _goal = pending);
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
            'file_too_large' => 'ファイルは1 MiB以下にしてください。',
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
      final bytes = _codec.encode(goal);
      final saved = await widget.files.save(
        mimeType: _jsonMimeType,
        fileName: 'goal-tracker-backup.json',
        contents: bytes,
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
      final bytes = await widget.files.open(mimeType: _jsonMimeType);
      if (!mounted || bytes == null) return;

      final goal = _codec.decode(bytes);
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
      if (await widget.repository.load() != null) {
        if (mounted) {
          _reload();
          setState(() => _error = '既存の目標があるため復元できません。');
        }
        return;
      }
      // Creating the singleton goal and inserting its records share one
      // transaction. A competing create fails on the singleton primary key.
      await widget.repository.create(goal);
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
        future: _goal,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (snapshot.hasError) ...[
                const Text('目標を読み込めませんでした。'),
                TextButton(onPressed: _reload, child: const Text('やり直す')),
              ] else if (snapshot.data case final goal?) ...[
                const Text('保存するJSONファイルには、目標名と記録が暗号化されずに含まれます。'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _busy ? null : () => _export(goal),
                  child: const Text('バックアップを書き出す'),
                ),
                const Text('復元は目標がないときに利用できます。'),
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

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/backup_files.dart';
import '../../domain/app_backup.dart';

class AllBackupScreen extends StatefulWidget {
  const AllBackupScreen({
    super.key,
    required this.repository,
    required this.files,
    required this.now,
  });

  final AppBackupRepository repository;
  final BackupFiles files;
  final DateTime Function() now;

  @override
  State<AllBackupScreen> createState() => _AllBackupScreenState();
}

class _AllBackupScreenState extends State<AllBackupScreen> {
  static const _mimeType = 'application/json';

  late var _isEmpty = widget.repository.canRestoreIntoEmpty();
  bool _busy = false;
  String? _error;

  void _reload() {
    setState(() {
      _isEmpty = widget.repository.canRestoreIntoEmpty();
    });
  }

  Future<void> _run(
    Future<void> Function() action, {
    required String failure,
    required String timeout,
    required String invalidFile,
  }) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on FormatException {
      if (mounted) setState(() => _error = invalidFile);
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = switch (error.code) {
          'file_too_large' => 'ファイルは1 MiB以下にしてください。',
          'file_timeout' => timeout,
          'file_busy' => '前のファイル操作が終了してからやり直してください。',
          _ => failure,
        };
      });
    } catch (_) {
      if (mounted) setState(() => _error = failure);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export() => _run(
    () async {
      final bytes = await widget.repository.export(widget.now());
      if (!mounted) return;
      final saved = await widget.files.save(
        mimeType: _mimeType,
        fileName: 'goal-tracker-all.json',
        contents: bytes,
      );
      if (mounted && saved) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('全件バックアップを書き出しました。')));
      }
    },
    failure: '書き出せませんでした。保存先に不完全なファイルが残っていないか確認してください。',
    timeout: '保存先から応答がありません。不完全なファイルが残っていないか確認し、別の保存先を試してください。',
    invalidFile: '全件バックアップが1 MiBを超えるため書き出せません。',
  );

  Future<void> _import() => _run(
    () async {
      final bytes = await widget.files.open(mimeType: _mimeType);
      if (!mounted || bytes == null) return;
      final backup = await widget.repository.inspect(bytes);
      if (!mounted) return;

      final counts = backup.counts;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('全件バックアップを復元しますか？'),
          content: Text('目標${counts.goals}件と記録${counts.records}件を復元します。'),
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
      final restored = await widget.repository.restoreIntoEmpty(backup);
      if (!mounted) return;
      if (!restored) {
        _reload();
        setState(() => _error = '既存の目標や記録があるため復元できません。');
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context, true);
      messenger.showSnackBar(const SnackBar(content: Text('全件バックアップを復元しました。')));
    },
    failure: '復元できませんでした。もう一度お試しください。',
    timeout: 'ファイルの読み込みが時間内に終わりませんでした。',
    invalidFile: 'このファイルを復元できません。Goal Trackerの全件バックアップを選んでください。',
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(title: const Text('全件バックアップ')),
      body: FutureBuilder<bool>(
        future: _isEmpty,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (snapshot.hasError) ...[
                const Text('アプリの保存状況を確認できませんでした。'),
                TextButton(onPressed: _reload, child: const Text('やり直す')),
              ] else ...[
                const Text('すべての目標と記録を、暗号化されていないJSONに保存します。保存先や共有先に注意してください。'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _busy ? null : _export,
                  child: const Text('全件を書き出す'),
                ),
                if (snapshot.data == true)
                  OutlinedButton(
                    onPressed: _busy ? null : _import,
                    child: const Text('全件バックアップを選ぶ'),
                  )
                else
                  const Text('復元は目標と記録が空の環境で利用できます。'),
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

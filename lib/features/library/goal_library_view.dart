import 'package:material_ui/material_ui.dart';

import '../../domain/goal_library.dart';
import '../../domain/calendar_day.dart';

class GoalLibraryView extends StatefulWidget {
  const GoalLibraryView({
    super.key,
    required this.entries,
    required this.repository,
    required this.today,
    required this.year,
    required this.changeYear,
    required this.onChanged,
    required this.openHistory,
    required this.openCumulativeDetail,
    this.openJournal,
    required this.summary,
  });
  final List<GoalListEntry> entries;
  final GoalLibrary repository;
  final DateTime Function() today;
  final int year;
  final ValueChanged<int> changeYear;
  final VoidCallback onChanged;
  final Future<void> Function(GoalListEntry) openHistory;
  final Future<void> Function(int) openCumulativeDetail;
  final Future<void> Function(GoalListEntry)? openJournal;
  final String? Function(GoalListEntry) summary;

  @override
  State<GoalLibraryView> createState() => _GoalLibraryViewState();
}

class _GoalLibraryViewState extends State<GoalLibraryView> {
  bool _busy = false;

  Future<void> _edit(GoalListEntry entry) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          _GoalInfoDialog(entry: entry, repository: widget.repository),
    );
    if (mounted && saved == true) widget.onChanged();
  }

  Future<void> _update(GoalListEntry entry, {required bool deleting}) async {
    if (_busy) return;
    final action = deleting ? '削除する' : '終了する';
    setState(() => _busy = true);
    var message = '変更できませんでした。もう一度お試しください。';
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(deleting ? '目標を削除しますか？' : '目標を終了しますか？'),
          content: Text(
            deleting
                ? '「${entry.name}」と記録${entry.recordCount}件を削除します。'
                : '終了した目標は「目標」タブで振り返れます。',
          ),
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
      if (deleting) {
        if (!await widget.repository.delete(
          entry.key,
          expectedRecordCount: entry.recordCount,
        )) {
          message = '記録件数が変わったため、目標を表示し直しました。';
          if (mounted) _notice(message);
        }
      } else {
        await widget.repository.close(entry.key, widget.today());
      }
      if (mounted) widget.onChanged();
    } on ArgumentError {
      if (mounted) _notice('目標の期間と記録の日付を確認してください。');
    } catch (_) {
      if (mounted) _notice(message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _notice(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final entries = widget.entries
        .where((entry) => entry.overlapsYear(widget.year))
        .toList();
    final dates = MaterialLocalizations.of(context);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: entries.isEmpty ? 2 : entries.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: '前年',
                onPressed: _busy
                    ? null
                    : () => widget.changeYear(widget.year - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                '${widget.year}年',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                tooltip: '翌年',
                onPressed: _busy
                    ? null
                    : () => widget.changeYear(widget.year + 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          );
        }
        if (entries.isEmpty) return const Center(child: Text('この年の目標はありません。'));
        final entry = entries[index - 1];
        final end = entry.lastDay;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton(
                  onPressed: _busy
                      ? null
                      : () {
                          if (entry.key.kind == GoalKind.cumulative) {
                            widget.openCumulativeDetail(entry.key.id);
                          } else {
                            widget.openHistory(entry);
                          }
                        },
                  child: Text(
                    entry.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Text(entry.key.kind.label),
                if (widget.summary(entry) case final summary?) Text(summary),
                Text(
                  '${dates.formatCompactDate(entry.startsOn)}〜${end == null ? '' : dates.formatCompactDate(end)}',
                ),
                if (entry.closedOn != null)
                  const Text('終了済み')
                else if (end != null &&
                    calendarDay(widget.today()).isAfter(end))
                  const Text('期限を過ぎました。'),
                if (entry.description case final description?)
                  Text(description),
                if (entry.reason case final reason?) Text('理由 $reason'),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: _busy ? null : () => widget.openHistory(entry),
                      child: const Text('履歴を見る'),
                    ),
                    if (widget.openJournal != null)
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => widget.openJournal!(entry),
                        child: const Text('追加記録'),
                      ),
                    TextButton(
                      onPressed: _busy ? null : () => _edit(entry),
                      child: const Text('目標を編集'),
                    ),
                    if (entry.closedOn == null &&
                        !calendarDay(widget.today()).isBefore(entry.startsOn))
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => _update(entry, deleting: false),
                        child: const Text('目標を終了'),
                      ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => _update(entry, deleting: true),
                      child: const Text('目標を削除'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GoalInfoDialog extends StatefulWidget {
  const _GoalInfoDialog({required this.entry, required this.repository});
  final GoalListEntry entry;
  final GoalLibrary repository;

  @override
  State<_GoalInfoDialog> createState() => _GoalInfoDialogState();
}

class _GoalInfoDialogState extends State<_GoalInfoDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.entry.name);
  late final _description = TextEditingController(
    text: widget.entry.description,
  );
  late final _reason = TextEditingController(text: widget.entry.reason);
  bool _saving = false;
  bool _failed = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await widget.repository.edit(
        widget.entry.key,
        name: _name.text,
        description: _description.text,
        reason: _reason.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      title: const Text('目標を編集'),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              enabled: !_saving,
              decoration: const InputDecoration(labelText: '目標名'),
              validator: (text) =>
                  (text ?? '').trim().isEmpty ? '目標名を入力してください。' : null,
            ),
            TextFormField(
              controller: _description,
              enabled: !_saving,
              maxLines: null,
              decoration: const InputDecoration(labelText: '説明'),
            ),
            TextFormField(
              controller: _reason,
              enabled: !_saving,
              maxLines: null,
              decoration: const InputDecoration(labelText: '理由'),
            ),
            if (_failed) const Text('保存できませんでした。もう一度お試しください。'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('キャンセル'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('保存'),
        ),
      ],
    ),
  );
}

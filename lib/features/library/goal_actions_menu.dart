import 'package:material_ui/material_ui.dart';

import '../../domain/calendar_day.dart';
import '../../domain/goal_library.dart';

enum _GoalAction { edit, conditions, close, delete }

class GoalActionsMenu extends StatefulWidget {
  const GoalActionsMenu({
    super.key,
    required this.entry,
    required this.repository,
    required this.today,
    required this.onChanged,
    this.onRevise,
    this.onDeleted,
  });

  final GoalListEntry? entry;
  final GoalLibrary repository;
  final DateTime Function() today;
  final VoidCallback onChanged;
  final Future<void> Function()? onRevise;
  final VoidCallback? onDeleted;

  @override
  State<GoalActionsMenu> createState() => _GoalActionsMenuState();
}

class _GoalActionsMenuState extends State<GoalActionsMenu> {
  bool _busy = false;

  Future<void> _select(_GoalAction action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (action == _GoalAction.conditions) {
        await widget.onRevise?.call();
        return;
      }
      final entry = widget.entry;
      if (entry == null) return;
      if (action == _GoalAction.edit) {
        final edited = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) =>
              _GoalInfoDialog(entry: entry, repository: widget.repository),
        );
        if (mounted && edited == true) widget.onChanged();
        return;
      }

      final deleting = action == _GoalAction.delete;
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
              child: Text(deleting ? '削除する' : '終了する'),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
      if (deleting) {
        final removed = await widget.repository.delete(
          entry.key,
          expectedRecordCount: entry.recordCount,
        );
        if (!mounted) return;
        if (!removed) {
          _notice('記録件数が変わったため、目標を表示し直しました。');
        } else {
          widget.onDeleted?.call();
        }
      } else {
        await widget.repository.close(entry.key, widget.today());
      }
      if (mounted) widget.onChanged();
    } on ArgumentError {
      if (mounted) _notice('目標の期間と記録の日付を確認してください。');
    } catch (_) {
      if (mounted) _notice('変更できませんでした。もう一度お試しください。');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _notice(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    if (entry == null && widget.onRevise == null) {
      return const SizedBox.shrink();
    }
    return PopupMenuButton<_GoalAction>(
      tooltip: '目標の操作',
      enabled: !_busy,
      onSelected: _select,
      itemBuilder: (_) => [
        if (entry != null)
          const PopupMenuItem(value: _GoalAction.edit, child: Text('目標を編集')),
        if (widget.onRevise != null)
          const PopupMenuItem(
            value: _GoalAction.conditions,
            child: Text('目標条件を変更'),
          ),
        if (entry != null &&
            entry.closedOn == null &&
            !calendarDay(widget.today()).isBefore(entry.startsOn))
          const PopupMenuItem(value: _GoalAction.close, child: Text('目標を終了')),
        if (entry != null)
          const PopupMenuItem(value: _GoalAction.delete, child: Text('目標を削除')),
      ],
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

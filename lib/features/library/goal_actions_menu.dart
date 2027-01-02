import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/calendar_day.dart';
import '../../domain/goal_library.dart';

enum _GoalAction { edit, conditions, close, delete }

class GoalActionsMenu extends StatelessWidget {
  const GoalActionsMenu({
    super.key,
    required this.entry,
    required this.repository,
    required this.today,
    required this.onChanged,
    required this.busy,
    required this.run,
    this.onRevise,
    this.onDeleted,
  });

  final GoalListEntry? entry;
  final GoalLibrary repository;
  final DateTime Function() today;
  final VoidCallback onChanged;
  final ValueListenable<bool> busy;
  final Future<void> Function(Future<void> Function()) run;
  final Future<void> Function()? onRevise;
  final VoidCallback? onDeleted;

  Future<void> _select(BuildContext context, _GoalAction action) async {
    final messenger = ScaffoldMessenger.of(context);
    void notice(String message) {
      if (messenger.mounted) {
        messenger.showSnackBar(SnackBar(content: Text(message)));
      }
    }

    try {
      if (action == _GoalAction.conditions) {
        await onRevise?.call();
        return;
      }
      final entry = this.entry;
      if (entry == null) return;
      if (action == _GoalAction.edit) {
        final edited = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => _GoalInfoDialog(entry: entry, repository: repository),
        );
        if (edited == true) onChanged();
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
      if (confirmed != true) return;
      if (deleting) {
        final removed = await repository.delete(
          entry.key,
          expectedRecordCount: entry.recordCount,
        );
        if (!removed) {
          notice('記録件数が変わったため、目標を表示し直しました。');
        } else if (context.mounted &&
            ModalRoute.of(context)?.isCurrent == true) {
          onDeleted?.call();
        }
      } else {
        await repository.close(entry.key, today());
      }
      onChanged();
    } on ArgumentError {
      notice('目標の期間と記録の日付を確認してください。');
    } catch (_) {
      notice('変更できませんでした。もう一度お試しください。');
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = this.entry;
    if (entry == null && onRevise == null) {
      return const SizedBox.shrink();
    }
    return ValueListenableBuilder<bool>(
      valueListenable: busy,
      builder: (context, busy, _) => PopupMenuButton<_GoalAction>(
        tooltip: '目標の操作',
        enabled: !busy,
        onSelected: (action) => run(() => _select(context, action)),
        itemBuilder: (_) => [
          if (entry != null)
            const PopupMenuItem(value: _GoalAction.edit, child: Text('目標を編集')),
          if (onRevise != null)
            const PopupMenuItem(
              value: _GoalAction.conditions,
              child: Text('目標条件を変更'),
            ),
          if (entry != null &&
              entry.closedOn == null &&
              !calendarDay(today()).isBefore(entry.startsOn))
            const PopupMenuItem(value: _GoalAction.close, child: Text('目標を終了')),
          if (entry != null)
            const PopupMenuItem(
              value: _GoalAction.delete,
              child: Text('目標を削除'),
            ),
        ],
      ),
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

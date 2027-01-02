import 'package:material_ui/material_ui.dart';

import '../../domain/goal_library.dart';
import '../../domain/calendar_day.dart';

class GoalLibraryView extends StatelessWidget {
  const GoalLibraryView({
    super.key,
    required this.entries,
    required this.busy,
    required this.onEdit,
    required this.onEnd,
    required this.onDelete,
    required this.today,
    required this.year,
    required this.changeYear,
    required this.openHistory,
    required this.openCumulativeDetail,
    this.openJournal,
    required this.summary,
  });
  final List<GoalListEntry> entries;
  final bool busy;
  final ValueChanged<GoalListEntry> onEdit;
  final ValueChanged<GoalListEntry> onEnd;
  final ValueChanged<GoalListEntry> onDelete;
  final DateTime Function() today;
  final int year;
  final ValueChanged<int> changeYear;
  final Future<void> Function(GoalListEntry) openHistory;
  final Future<void> Function(int) openCumulativeDetail;
  final Future<void> Function(GoalListEntry)? openJournal;
  final String? Function(GoalListEntry) summary;

  @override
  Widget build(BuildContext context) {
    final visible = entries.where((entry) => entry.overlapsYear(year)).toList();
    final dates = MaterialLocalizations.of(context);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: visible.isEmpty ? 2 : visible.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: '前年',
                onPressed: busy ? null : () => changeYear(year - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              Text('$year年', style: Theme.of(context).textTheme.titleLarge),
              IconButton(
                tooltip: '翌年',
                onPressed: busy ? null : () => changeYear(year + 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          );
        }
        if (visible.isEmpty) return const Center(child: Text('この年の目標はありません。'));
        final entry = visible[index - 1];
        final end = entry.lastDay;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton(
                  onPressed: busy
                      ? null
                      : () {
                          if (entry.key.kind == GoalKind.cumulative) {
                            openCumulativeDetail(entry.key.id);
                          } else {
                            openHistory(entry);
                          }
                        },
                  child: Text(
                    entry.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Text(entry.key.kind.label),
                if (summary(entry) case final summary?) Text(summary),
                Text(
                  '${dates.formatCompactDate(entry.startsOn)}〜${end == null ? '' : dates.formatCompactDate(end)}',
                ),
                if (entry.closedOn != null)
                  const Text('終了済み')
                else if (end != null && calendarDay(today()).isAfter(end))
                  const Text('期限を過ぎました。'),
                if (entry.description case final description?)
                  Text(description),
                if (entry.reason case final reason?) Text('理由 $reason'),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: busy ? null : () => openHistory(entry),
                      child: const Text('履歴を見る'),
                    ),
                    if (openJournal case final open?)
                      TextButton(
                        onPressed: busy ? null : () => open(entry),
                        child: const Text('追加記録'),
                      ),
                    TextButton(
                      onPressed: busy ? null : () => onEdit(entry),
                      child: const Text('目標を編集'),
                    ),
                    if (entry.closedOn == null &&
                        !calendarDay(today()).isBefore(entry.startsOn))
                      TextButton(
                        onPressed: busy ? null : () => onEnd(entry),
                        child: const Text('目標を終了'),
                      ),
                    TextButton(
                      onPressed: busy ? null : () => onDelete(entry),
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

Future<bool?> showGoalInfoDialog(
  BuildContext context,
  GoalListEntry entry,
  GoalLibrary repository,
) => showDialog<bool>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _GoalInfoDialog(entry: entry, repository: repository),
);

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

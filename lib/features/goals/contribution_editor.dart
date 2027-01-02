import 'package:material_ui/material_ui.dart';

import '../../domain/cumulative_goal.dart';
import '../../domain/cumulative_goal_repository.dart';
import 'record_input_sheet.dart';

String? validateCount(
  String? text, {
  required int minimum,
  int maximum = CumulativeGoal.maxCount,
}) {
  final input = text ?? '';
  final count = RegExp(r'^[0-9]+$').hasMatch(input)
      ? int.tryParse(input)
      : null;
  if (count != null && count >= minimum && count <= maximum) return null;
  final limit = maximum == CumulativeGoal.maxCount ? '999,999,999' : '$maximum';
  return '$minimum〜$limit の整数を入力してください。';
}

DateTime lastRecordableDay(CumulativeGoal goal, DateTime today) {
  final reference = calendarDay(today);
  final deadline = goal.endsOn;
  return deadline != null && deadline.isBefore(reference)
      ? deadline
      : reference;
}

Future<bool?> showContributionEditor(
  BuildContext context, {
  required CumulativeGoalRepository repository,
  required SavedCumulativeGoal savedGoal,
  required DateTime Function() today,
  required DateTime day,
  int? savedCount,
  VoidCallback? onAdditional,
  Map<DateTime, int>? calendarCounts,
}) => showRecordInputSheet(
  context,
  (context) => _ContributionEditor(
    repository: repository,
    savedGoal: savedGoal,
    today: today,
    day: day,
    savedCount: savedCount,
    onAdditional: onAdditional,
    calendarCounts: calendarCounts,
  ),
);

class _ContributionEditor extends StatefulWidget {
  const _ContributionEditor({
    required this.repository,
    required this.savedGoal,
    required this.today,
    required this.day,
    this.savedCount,
    this.onAdditional,
    this.calendarCounts,
  });

  final CumulativeGoalRepository repository;
  final SavedCumulativeGoal savedGoal;
  final DateTime Function() today;
  final DateTime day;
  final int? savedCount;
  final VoidCallback? onAdditional;
  final Map<DateTime, int>? calendarCounts;

  @override
  State<_ContributionEditor> createState() => _ContributionEditorState();
}

class _ContributionEditorState extends State<_ContributionEditor> {
  final _form = GlobalKey<FormState>();
  late final _count = TextEditingController(
    text: widget.savedCount?.toString(),
  );
  late var _day = widget.day;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  Future<void> _chooseDay() async {
    final counts = widget.calendarCounts!;
    final goal = widget.savedGoal.goal;
    final now = widget.today();
    final last = lastRecordableDay(goal, now);
    if (_day.isAfter(last)) {
      _showError('目標の期間と入力内容を確認してください。');
      return;
    }
    final chosen = await showDatePicker(
      context: context,
      firstDate: goal.startsOn,
      lastDate: last,
      initialDate: _day,
      currentDate: now,
      selectableDayPredicate: (day) {
        final date = calendarDay(day);
        return date == widget.day || !counts.containsKey(date);
      },
    );
    if (mounted && chosen != null) setState(() => _day = calendarDay(chosen));
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    await _apply(
      () => widget.repository.saveContribution(
        goalId: widget.savedGoal.id,
        count: int.parse(_count.text),
        today: widget.today(),
        day: _day,
        previousDay: widget.savedCount == null ? null : widget.day,
      ),
      failure: '保存できませんでした。もう一度お試しください。',
    );
  }

  Future<void> _delete() async {
    if (_busy) return;
    setState(() => _busy = true);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('この記録を削除しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('削除する'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (confirmed != true) {
      setState(() => _busy = false);
      return;
    }
    await _apply(
      () => widget.repository.deleteContribution(
        goalId: widget.savedGoal.id,
        day: widget.day,
      ),
      failure: '削除できませんでした。もう一度お試しください。',
    );
  }

  Future<void> _apply(
    Future<void> Function() change, {
    required String failure,
  }) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await change();
    } on ArgumentError {
      _showError('目標の期間と入力内容を確認してください。');
      return;
    } catch (_) {
      _showError(failure);
      return;
    }
    if (mounted) Navigator.pop(context, true);
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: RecordInputSheet(
      onAdditional: _busy ? null : widget.onAdditional,
      title: widget.savedCount == null ? '記録を追加' : '記録を編集',
      content: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.savedGoal.goal.name),
            if (widget.savedCount != null && widget.calendarCounts != null)
              TextButton.icon(
                onPressed: _busy ? null : _chooseDay,
                icon: const Icon(Icons.edit_calendar_outlined),
                label: Text(
                  MaterialLocalizations.of(context).formatFullDate(_day),
                ),
              )
            else
              Text(MaterialLocalizations.of(context).formatFullDate(_day)),
            TextFormField(
              controller: _count,
              enabled: !_busy,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '回数',
                suffixText: '回',
              ),
              keyboardType: TextInputType.number,
              validator: (text) => validateCount(
                text,
                minimum: 0,
                maximum: CumulativeGoal.contributionLimit(widget.savedCount),
              ),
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
      delete: widget.savedCount == null
          ? null
          : TextButton(
              onPressed: _busy ? null : _delete,
              child: const Text('削除'),
            ),
      cancel: TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const Text('キャンセル'),
      ),
      save: FilledButton(
        onPressed: _busy ? null : _save,
        child: Text(_busy ? '保存中…' : '保存'),
      ),
    ),
  );
}

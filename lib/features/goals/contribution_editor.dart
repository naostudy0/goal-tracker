import 'package:material_ui/material_ui.dart';

import '../../domain/cumulative_goal.dart';
import '../../domain/cumulative_goal_repository.dart';

String? validateCount(String? text, {required int minimum}) {
  final input = text ?? '';
  final count = RegExp(r'^[0-9]+$').hasMatch(input)
      ? int.tryParse(input)
      : null;
  return count == null || count < minimum || count > CumulativeGoal.maxCount
      ? '$minimum〜999,999,999 の整数を入力してください。'
      : null;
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
  bool pickDay = false,
  SavedContribution? savedContribution,
}) => showDialog<bool>(
  context: context,
  barrierDismissible: false,
  builder: (context) => _ContributionEditor(
    repository: repository,
    savedGoal: savedGoal,
    today: today,
    pickDay: pickDay,
    savedContribution: savedContribution,
  ),
);

class _ContributionEditor extends StatefulWidget {
  const _ContributionEditor({
    required this.repository,
    required this.savedGoal,
    required this.today,
    required this.pickDay,
    this.savedContribution,
  });

  final CumulativeGoalRepository repository;
  final SavedCumulativeGoal savedGoal;
  final DateTime Function() today;
  final bool pickDay;
  final SavedContribution? savedContribution;

  @override
  State<_ContributionEditor> createState() => _ContributionEditorState();
}

class _ContributionEditorState extends State<_ContributionEditor> {
  final _form = GlobalKey<FormState>();
  late final _count = TextEditingController(
    text: widget.savedContribution?.contribution.count.toString(),
  );
  late DateTime _day =
      widget.savedContribution?.contribution.day ??
      lastRecordableDay(widget.savedGoal.goal, widget.today());
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  Future<void> _chooseDay() async {
    final goal = widget.savedGoal.goal;
    final now = widget.today();
    final last = lastRecordableDay(goal, now);
    if (last.isBefore(goal.startsOn)) {
      setState(() => _error = '目標の開始日より前の記録は入力できません。');
      return;
    }
    final chosen = await showDatePicker(
      context: context,
      firstDate: goal.startsOn,
      lastDate: last,
      currentDate: now,
      initialDate: _day.isAfter(last) ? last : _day,
    );
    if (mounted && chosen != null) {
      setState(() => _day = calendarDay(chosen));
    }
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    await _apply(
      () => widget.repository.saveContribution(
        goalId: widget.savedGoal.id,
        count: int.parse(_count.text),
        today: widget.today(),
        day: widget.pickDay ? _day : null,
        contributionId: widget.savedContribution?.id,
      ),
      failure: '保存できませんでした。もう一度お試しください。',
    );
  }

  Future<void> _delete(int contributionId) async {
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
        contributionId: contributionId,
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
    child: AlertDialog(
      scrollable: true,
      title: Text(switch ((widget.savedContribution, widget.pickDay)) {
        (_?, _) => '記録を訂正',
        (null, true) => '記録を追加',
        (null, false) => '今日の回数を記録',
      }),
      content: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.savedGoal.goal.name),
            if (widget.pickDay)
              TextButton(
                onPressed: _busy ? null : _chooseDay,
                child: Text(
                  MaterialLocalizations.of(context).formatFullDate(_day),
                ),
              ),
            TextFormField(
              controller: _count,
              enabled: !_busy,
              autofocus: !widget.pickDay,
              decoration: const InputDecoration(
                labelText: '回数',
                suffixText: '回',
              ),
              keyboardType: TextInputType.number,
              validator: (text) => validateCount(text, minimum: 0),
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
        if (widget.savedContribution case final saved?)
          TextButton(
            onPressed: _busy ? null : () => _delete(saved.id),
            child: const Text('削除'),
          ),
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const Text('キャンセル'),
        ),
        FilledButton(onPressed: _busy ? null : _save, child: const Text('保存')),
      ],
    ),
  );
}

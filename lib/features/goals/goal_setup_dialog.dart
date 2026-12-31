import 'package:material_ui/material_ui.dart';

import '../../domain/calendar_day.dart';

class GoalSetupDialog extends StatefulWidget {
  const GoalSetupDialog({
    super.key,
    required this.title,
    required this.today,
    required this.save,
    this.fields = const [],
    this.name = '',
    this.startsOn,
    this.endsOn,
  });

  final String title;
  final DateTime Function() today;
  final Future<void> Function(String name, DateTime startsOn, DateTime? endsOn)
  save;
  final List<Widget> fields;
  final String name;
  final DateTime? startsOn;
  final DateTime? endsOn;

  @override
  State<GoalSetupDialog> createState() => _GoalSetupDialogState();
}

class _GoalSetupDialogState extends State<GoalSetupDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.name);
  late var _start = calendarDay(widget.startsOn ?? widget.today());
  late var _end = widget.endsOn;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pick({required bool deadline}) async {
    final today = widget.today();
    final floor = DateTime.utc(today.year - 20);
    final ceiling = DateTime.utc(today.year + 20, 12, 31);
    final first = deadline ? _start : (_start.isBefore(floor) ? _start : floor);
    final current = deadline ? _end ?? _start : _start;
    final last = current.isAfter(ceiling) ? current : ceiling;
    final date = await showDatePicker(
      context: context,
      currentDate: today,
      firstDate: first,
      lastDate: last.isBefore(first) ? first : last,
      initialDate: current.isBefore(first) ? first : current,
    );
    if (date == null || !mounted) return;
    setState(() {
      if (deadline) {
        _end = calendarDay(date);
      } else {
        _start = calendarDay(date);
      }
      _error = null;
    });
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    if (_end case final day? when day.isBefore(_start)) {
      setState(() => _error = '期限は開始日以降の日付を選んでください。');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.save(_name.text, _start, _end);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = '保存できませんでした。入力内容を確認してもう一度お試しください。';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        scrollable: true,
        title: Text(widget.title),
        content: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                autofocus: true,
                enabled: !_saving,
                decoration: const InputDecoration(labelText: '目標名'),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? '目標名を入力してください。' : null,
              ),
              TextButton(
                onPressed: _saving ? null : () => _pick(deadline: false),
                child: Text('開始日 ${localizations.formatMediumDate(_start)}'),
              ),
              Wrap(
                children: [
                  TextButton(
                    onPressed: _saving ? null : () => _pick(deadline: true),
                    child: Text(
                      _end == null
                          ? '期限を設定（任意）'
                          : '期限 ${localizations.formatMediumDate(_end!)}',
                    ),
                  ),
                  if (_end != null)
                    TextButton(
                      onPressed: _saving
                          ? null
                          : () => setState(() => _end = null),
                      child: const Text('期限なしにする'),
                    ),
                ],
              ),
              AbsorbPointer(
                absorbing: _saving,
                child: Column(children: widget.fields),
              ),
              if (_error case final error?)
                Text(
                  error,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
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
            child: Text(_saving ? '保存中…' : '保存'),
          ),
        ],
      ),
    );
  }
}

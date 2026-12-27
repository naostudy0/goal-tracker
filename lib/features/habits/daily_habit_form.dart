import 'package:material_ui/material_ui.dart';

import '../../domain/calendar_day.dart';
import '../../domain/daily_habit_repository.dart';

class DailyHabitForm extends StatefulWidget {
  const DailyHabitForm({
    super.key,
    required this.repository,
    required this.today,
  });

  final DailyHabitRepository repository;
  final DateTime Function() today;

  @override
  State<DailyHabitForm> createState() => _DailyHabitFormState();
}

class _DailyHabitFormState extends State<DailyHabitForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  late DateTime _start = calendarDay(widget.today());
  DateTime? _end;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool deadline}) async {
    final now = widget.today();
    final first = deadline ? _start : DateTime.utc(now.year - 20);
    final current = deadline ? _end ?? _start : _start;
    final date = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: DateTime(now.year + 20, 12, 31),
      initialDate: current.isBefore(first) ? first : current,
      currentDate: now,
    );
    if (!mounted || date == null) return;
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
    if (_end case final end? when end.isBefore(_start)) {
      setState(() => _error = '期限は開始日以降の日付を選んでください。');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.repository.create(
        name: _name.text,
        startsOn: _start,
        endsOn: _end,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = '保存できませんでした。もう一度お試しください。';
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
        title: const Text('毎日の習慣を作る'),
        content: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                autofocus: true,
                controller: _name,
                enabled: !_saving,
                decoration: const InputDecoration(labelText: '習慣名'),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? '習慣名を入力してください。' : null,
              ),
              TextButton(
                onPressed: _saving ? null : () => _pickDate(deadline: false),
                child: Text('開始日 ${localizations.formatMediumDate(_start)}'),
              ),
              Wrap(
                children: [
                  TextButton(
                    onPressed: _saving ? null : () => _pickDate(deadline: true),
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

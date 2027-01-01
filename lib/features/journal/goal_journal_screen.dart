import 'package:material_ui/material_ui.dart';

import '../../domain/calendar_day.dart';
import '../../domain/daily_habit.dart';
import '../../domain/goal_journal.dart';
import '../../domain/goal_library.dart';
import '../../domain/latest_value_goal.dart';
import '../goals/dated_entry_dialog.dart';
import '../goals/record_input_sheet.dart';

Future<bool?> showJournalEntrySheet(
  BuildContext context, {
  required GoalListEntry goal,
  required GoalJournalRepository repository,
  required DateTime Function() today,
  required List<JournalField> fields,
  JournalEntry? saved,
}) => showRecordInputSheet(
  context,
  (_) => _JournalEntryDialog(
    goal: goal,
    repository: repository,
    today: today,
    fields: fields,
    saved: saved,
  ),
);

class GoalJournalScreen extends StatefulWidget {
  const GoalJournalScreen({
    super.key,
    required this.goal,
    required this.repository,
    required this.today,
  });

  final GoalListEntry goal;
  final GoalJournalRepository repository;
  final DateTime Function() today;

  @override
  State<GoalJournalScreen> createState() => _GoalJournalScreenState();
}

class _GoalJournalScreenState extends State<GoalJournalScreen> {
  late var _journal = widget.repository.load(widget.goal.key);
  bool _busy = false;

  void _reload() {
    final pending = widget.repository.load(widget.goal.key);
    setState(() {
      _journal = pending;
    });
  }

  Future<void> _addField() async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          _FieldDialog(goal: widget.goal.key, repository: widget.repository),
    );
    if (mounted && saved == true) _reload();
  }

  Future<void> _record(Journal journal, [JournalEntry? saved]) async {
    final changed = await showJournalEntrySheet(
      context,
      goal: widget.goal,
      repository: widget.repository,
      today: widget.today,
      fields: journal.fields,
      saved: saved,
    );
    if (mounted && changed == true) _reload();
  }

  Future<void> _confirm(
    String title,
    String action,
    Future<void> Function() update,
  ) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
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
      if (confirmed != true || !mounted) return;
      await update();
      if (mounted) _reload();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('更新できませんでした。もう一度お試しください。')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(title: const Text('追加記録')),
      body: FutureBuilder(
        future: _journal,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: _reload,
                child: const Text('読み込みをやり直す'),
              ),
            );
          }
          final journal = snapshot.data!;
          final fields = {for (final field in journal.fields) field.id: field};
          final editable = !_busy && widget.goal.closedOn == null;
          final today = widget.today();
          final from = _firstRecordableDay(widget.goal, today);
          final canRecord =
              editable && !from.isAfter(_lastRecordableDay(widget.goal, today));
          final localizations = MaterialLocalizations.of(context);
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: journal.entries.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.goal.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        if (canRecord)
                          FilledButton(
                            onPressed: () => _record(journal),
                            child: const Text('記録を追加'),
                          ),
                        if (editable)
                          TextButton(
                            onPressed: _addField,
                            child: const Text('記録項目を追加'),
                          ),
                      ],
                    ),
                    if (fields.isNotEmpty)
                      ExpansionTile(
                        title: const Text('記録項目'),
                        children: [
                          for (final field in fields.values)
                            ListTile(
                              title: Text(field.label),
                              subtitle: Text(
                                [
                                  field.kind.label,
                                  ?field.unit,
                                  if (field.retiredOn != null) '入力終了',
                                ].join('・'),
                              ),
                              trailing: editable && field.retiredOn == null
                                  ? IconButton(
                                      icon: const Icon(Icons.archive_outlined),
                                      tooltip: '項目の入力を終了',
                                      onPressed: () => _confirm(
                                        '「${field.label}」の入力を終了しますか？',
                                        '終了する',
                                        () => widget.repository.retireField(
                                          widget.goal.key,
                                          field.id,
                                          widget.today(),
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                        ],
                      ),
                    if (journal.entries.isEmpty) const Text('追加記録はまだありません。'),
                  ],
                );
              }
              final entry = journal.entries[index - 1];
              final canEdit = editable && !entry.day.isBefore(from);
              return ListTile(
                title: Text(localizations.formatFullDate(entry.day)),
                subtitle: Text(
                  [
                    for (final value in entry.values.entries)
                      '${fields[value.key]!.label} ${fields[value.key]!.display(value.value)}',
                    if (entry.note case final note?) 'メモ $note',
                  ].join('\n'),
                ),
                onTap: canEdit ? () => _record(journal, entry) : null,
                trailing: canEdit
                    ? IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: '記録を削除',
                        onPressed: () => _confirm(
                          'この記録を削除しますか？',
                          '削除する',
                          () => widget.repository.delete(
                            widget.goal.key,
                            entry.id,
                            widget.today(),
                          ),
                        ),
                      )
                    : null,
              );
            },
          );
        },
      ),
    ),
  );
}

DateTime _firstRecordableDay(GoalListEntry goal, DateTime now) {
  if (goal.key.kind != GoalKind.habit) return goal.startsOn;
  final floor = calendarDay(now)
      .subtract(const Duration(days: DailyHabit.correctionDays));
  return floor.isAfter(goal.startsOn) ? floor : goal.startsOn;
}

DateTime _lastRecordableDay(GoalListEntry goal, DateTime now) {
  final day = calendarDay(now);
  final end = goal.endsOn;
  return end != null && end.isBefore(day) ? end : day;
}

class _FieldDialog extends StatefulWidget {
  const _FieldDialog({required this.goal, required this.repository});
  final GoalKey goal;
  final GoalJournalRepository repository;

  @override
  State<_FieldDialog> createState() => _FieldDialogState();
}

class _FieldDialogState extends State<_FieldDialog> {
  final _label = TextEditingController();
  final _unit = TextEditingController();
  final _form = GlobalKey<FormState>();
  var _kind = JournalFieldKind.number;
  var _busy = false;
  var _failed = false;

  @override
  void dispose() {
    _label.dispose();
    _unit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await widget.repository.addField(
        widget.goal,
        label: _label.text,
        kind: _kind,
        unit: _unit.text,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: AlertDialog(
      title: const Text('記録項目を追加'),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _label,
              enabled: !_busy,
              decoration: const InputDecoration(labelText: '項目名'),
              validator: (text) =>
                  (text ?? '').trim().isEmpty ? '項目名を入力してください。' : null,
            ),
            DropdownButtonFormField<JournalFieldKind>(
              initialValue: _kind,
              decoration: const InputDecoration(labelText: '入力形式'),
              items: [
                for (final kind in JournalFieldKind.values)
                  DropdownMenuItem(value: kind, child: Text(kind.label)),
              ],
              onChanged: _busy
                  ? null
                  : (value) {
                      if (value != null) setState(() => _kind = value);
                    },
            ),
            if (_kind == JournalFieldKind.number)
              TextFormField(
                controller: _unit,
                enabled: !_busy,
                decoration: const InputDecoration(labelText: '単位'),
                validator: (text) =>
                    (text ?? '').trim().isEmpty ? '単位を入力してください。' : null,
              ),
            if (_failed) const Text('保存できませんでした。もう一度お試しください。'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const Text('キャンセル'),
        ),
        FilledButton(onPressed: _busy ? null : _save, child: const Text('保存')),
      ],
    ),
  );
}

class _JournalEntryDialog extends StatefulWidget {
  const _JournalEntryDialog({
    required this.goal,
    required this.repository,
    required this.today,
    required this.fields,
    required this.saved,
  });
  final GoalListEntry goal;
  final GoalJournalRepository repository;
  final DateTime Function() today;
  final List<JournalField> fields;
  final JournalEntry? saved;

  @override
  State<_JournalEntryDialog> createState() => _JournalEntryDialogState();
}

class _JournalEntryDialogState extends State<_JournalEntryDialog> {
  late final _active = widget.fields
      .where((field) => field.retiredOn == null)
      .toList();
  late final _note = TextEditingController(text: widget.saved?.note);
  late final _inputs = {
    for (final field in _active)
      if (field.kind != JournalFieldKind.check)
        field.id: TextEditingController(text: _initial(field)),
  };
  late final _checks = {
    for (final field in _active)
      if (widget.saved?.values[field.id] case JournalCheck(:final checked))
        field.id: checked.toString(),
  };

  String? _initial(JournalField field) =>
      switch (widget.saved?.values[field.id]) {
        JournalAmount(:final amount) =>
          field.kind == JournalFieldKind.number
              ? formatMeasurement(amount)
              : amount.toString(),
        JournalText(:final text) => text,
        _ => null,
      };

  @override
  void dispose() {
    _note.dispose();
    for (final input in _inputs.values) {
      input.dispose();
    }
    super.dispose();
  }

  String _value(JournalField field) =>
      _checks[field.id] ?? _inputs[field.id]?.text ?? '';

  @override
  Widget build(BuildContext context) => DatedEntryDialog(
    goalName: widget.goal.name,
    inSheet: true,
    title: widget.saved == null ? '記録を追加' : '記録を編集',
    today: widget.today,
    firstDate: _firstRecordableDay(widget.goal, widget.today()),
    lastDate: (day) => _lastRecordableDay(widget.goal, day),
    initialDate: widget.saved?.day,
    fields: (saving) => [
      for (final field in _active)
        if (field.kind == JournalFieldKind.check)
          DropdownButtonFormField<String>(
            initialValue: _checks[field.id] ?? '',
            decoration: InputDecoration(labelText: field.label),
            items: const [
              DropdownMenuItem(value: '', child: Text('未記録')),
              DropdownMenuItem(value: 'true', child: Text('実施')),
              DropdownMenuItem(value: 'false', child: Text('未実施')),
            ],
            onChanged: saving
                ? null
                : (value) => _checks[field.id] = value ?? '',
          )
        else
          TextFormField(
            controller: _inputs[field.id],
            enabled: !saving,
            decoration: InputDecoration(
              labelText: field.label,
              suffixText: field.unit,
            ),
            keyboardType: switch (field.kind) {
              JournalFieldKind.number => const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              JournalFieldKind.minutes => TextInputType.number,
              _ => TextInputType.multiline,
            },
            maxLines: field.kind == JournalFieldKind.text ? 3 : 1,
            validator: (text) {
              try {
                field.kind.parse(text ?? '');
                return null;
              } on FormatException {
                return field.kind == JournalFieldKind.minutes
                    ? '分を0以上の整数で入力してください。'
                    : '小数点以下2桁までの数値を入力してください。';
              }
            },
          ),
      TextFormField(
        controller: _note,
        enabled: !saving,
        maxLines: 3,
        decoration: const InputDecoration(labelText: 'メモ'),
        validator: (text) {
          final retainsValue = widget.fields.any(
            (field) =>
                field.retiredOn != null &&
                (widget.saved?.values.containsKey(field.id) ?? false),
          );
          return (text ?? '').trim().isEmpty &&
                  _active.every((field) => _value(field).trim().isEmpty) &&
                  !retainsValue
              ? '項目かメモを入力してください。'
              : null;
        },
      ),
    ],
    save: (day) => widget.repository.save(
      widget.goal.key,
      day: day,
      now: widget.today(),
      note: _note.text,
      entryId: widget.saved?.id,
      values: {
        for (final field in _active) field.id: ?field.kind.parse(_value(field)),
      },
    ),
  );
}

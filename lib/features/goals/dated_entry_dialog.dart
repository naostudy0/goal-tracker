import 'package:material_ui/material_ui.dart';

import '../../domain/calendar_day.dart';
import 'record_input_sheet.dart';

class DatedEntryDialog extends StatefulWidget {
  const DatedEntryDialog({
    super.key,
    required this.title,
    required this.today,
    required this.firstDate,
    required this.lastDate,
    required this.fields,
    required this.save,
    this.initialDate,
    this.goalName,
    this.inSheet = false,
    this.onAdditional,
  });

  final String title;
  final DateTime Function() today;
  final DateTime firstDate;
  final DateTime Function(DateTime) lastDate;
  final List<Widget> Function(bool saving) fields;
  final Future<void> Function(DateTime day) save;
  final DateTime? initialDate;
  final String? goalName;
  final bool inSheet;
  final VoidCallback? onAdditional;

  @override
  State<DatedEntryDialog> createState() => _DatedEntryDialogState();
}

class _DatedEntryDialogState extends State<DatedEntryDialog> {
  final _form = GlobalKey<FormState>();
  late var _day = widget.initialDate ?? widget.lastDate(widget.today());
  bool _saving = false;
  String? _error;

  Future<void> _pick() async {
    final today = widget.today();
    final last = widget.lastDate(today);
    if (last.isBefore(widget.firstDate)) {
      setState(() => _error = '目標の開始前です。');
      return;
    }
    final date = await showDatePicker(
      context: context,
      firstDate: widget.firstDate,
      lastDate: last,
      currentDate: today,
      initialDate: _day.isAfter(last) ? last : _day,
    );
    if (mounted && date != null) setState(() => _day = calendarDay(date));
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.save(_day);
      if (mounted) Navigator.pop(context, true);
    } on ArgumentError {
      _failed('日付と入力内容を確認してください。');
    } catch (_) {
      _failed('保存できませんでした。もう一度お試しください。');
    }
  }

  void _failed(String message) {
    if (mounted) {
      setState(() {
        _saving = false;
        _error = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.goalName case final name?) Text(name),
          TextButton(
            onPressed: _saving ? null : _pick,
            child: Text(
              '日付 ${MaterialLocalizations.of(context).formatMediumDate(_day)}',
            ),
          ),
          ...widget.fields(_saving),
          if (_error case final error?)
            Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    );
    final cancel = TextButton(
      onPressed: _saving ? null : () => Navigator.pop(context),
      child: const Text('キャンセル'),
    );
    final save = FilledButton(
      onPressed: _saving ? null : _save,
      child: Text(_saving ? '保存中…' : '保存'),
    );
    return PopScope(
      canPop: !_saving,
      child: widget.inSheet
          ? RecordInputSheet(
              onAdditional: _saving ? null : widget.onAdditional,
              title: widget.title,
              content: content,
              save: save,
              cancel: cancel,
            )
          : AlertDialog(
              scrollable: true,
              title: Text(widget.title),
              content: content,
              actions: [cancel, save],
            ),
    );
  }
}

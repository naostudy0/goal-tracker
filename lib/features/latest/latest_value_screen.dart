import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/latest_value_goal.dart';
import '../../domain/latest_value_repository.dart';
import '../goals/dated_entry_dialog.dart';
import '../goals/record_input_sheet.dart';
import '../goals/goal_setup_dialog.dart';
import '../goals/home_goal_card.dart';

class LatestValueSetup extends StatefulWidget {
  const LatestValueSetup({
    super.key,
    required this.repository,
    required this.today,
  });
  final LatestValueRepository repository;
  final DateTime Function() today;

  @override
  State<LatestValueSetup> createState() => _LatestValueSetupState();
}

class _LatestValueSetupState extends State<LatestValueSetup> {
  final _target = TextEditingController();
  final _unit = TextEditingController();
  ValueComparison _comparison = ValueComparison.atMost;

  @override
  void dispose() {
    _target.dispose();
    _unit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GoalSetupDialog(
    title: '最新値の目標を作る',
    today: widget.today,
    fields: [
      _valueField(_target, '基準値'),
      TextFormField(
        controller: _unit,
        decoration: const InputDecoration(labelText: '単位'),
        validator: (text) =>
            (text ?? '').trim().isEmpty ? '単位を入力してください。' : null,
      ),
      DropdownButtonFormField<ValueComparison>(
        initialValue: _comparison,
        decoration: const InputDecoration(labelText: '達成条件'),
        items: const [
          DropdownMenuItem(value: ValueComparison.atMost, child: Text('以下')),
          DropdownMenuItem(value: ValueComparison.atLeast, child: Text('以上')),
        ],
        onChanged: (value) {
          if (value != null) _comparison = value;
        },
      ),
    ],
    save: (name, start, end) async {
      await widget.repository.create(
        LatestValueGoal(
          name: name,
          unit: _unit.text,
          target: parseMeasurement(_target.text)!,
          comparison: _comparison,
          startsOn: start,
          endsOn: end,
        ),
      );
    },
  );
}

Future<bool?> showMeasurement(
  BuildContext context, {
  required SavedLatestValueGoal saved,
  required LatestValueRepository repository,
  required DateTime Function() today,
  VoidCallback? onAdditional,
  SavedMeasurement? entry,
}) => showRecordInputSheet(
  context,
  (_) => _MeasurementDialog(
    saved: saved,
    repository: repository,
    today: today,
    entry: entry,
    onAdditional: onAdditional,
  ),
);

class LatestValueCard extends StatelessWidget {
  const LatestValueCard({
    super.key,
    required this.goal,
    required this.day,
    required this.onRecord,
    required this.onHistory,
  });
  final LatestValueGoal goal;
  final DateTime day;
  final VoidCallback onRecord;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    return HomeGoalCard(
      name: goal.name,
      action: '測定値を記録',
      onRecord: onRecord,
      onOpen: onHistory,
      summary: _LatestStatus(goal: goal, today: day),
    );
  }
}

class LatestValueScreen extends StatefulWidget {
  const LatestValueScreen({
    super.key,
    required this.goalId,
    required this.repository,
    required this.today,
    required this.referenceDay,
    this.readOnly = false,
    this.menu,
    this.extras,
    this.onChanged,
    this.onAdditional,
  });
  final int goalId;
  final LatestValueRepository repository;
  final DateTime Function() today;
  final ValueListenable<DateTime> referenceDay;
  final bool readOnly;
  final Widget? menu;
  final Widget? extras;
  final VoidCallback? onChanged;
  final VoidCallback? onAdditional;

  @override
  State<LatestValueScreen> createState() => _LatestValueScreenState();
}

class _LatestValueScreenState extends State<LatestValueScreen> {
  late var _data = _load();
  bool _deleting = false;

  Future<(SavedLatestValueGoal, List<SavedMeasurement>)> _load() async => (
    await widget.repository.load(widget.goalId),
    await widget.repository.loadHistory(widget.goalId),
  );

  void _reload() {
    final pending = _load();
    setState(() {
      _data = pending;
    });
    widget.onChanged?.call();
  }

  Future<void> _record(
    SavedLatestValueGoal goal, [
    SavedMeasurement? entry,
  ]) async {
    final saved = await showMeasurement(
      context,
      saved: goal,
      repository: widget.repository,
      today: widget.today,
      entry: entry,
      onAdditional: widget.onAdditional,
    );
    if (mounted && saved == true) _reload();
  }

  Future<void> _delete(SavedMeasurement entry) async {
    if (_deleting) return;
    setState(() => _deleting = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('この測定を削除しますか？'),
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
      if (!mounted || confirmed != true) return;
      await widget.repository.deleteMeasurement(
        goalId: widget.goalId,
        measurementId: entry.id,
      );
      if (mounted) _reload();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('削除できませんでした。もう一度お試しください。')),
        );
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.referenceDay,
    builder: (context, _) => _buildScreen(context),
  );

  Widget _buildScreen(BuildContext context) => PopScope(
    canPop: !_deleting,
    child: Scaffold(
      appBar: AppBar(title: const Text('測定の履歴'), actions: [?widget.menu]),
      body: FutureBuilder(
        future: _data,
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
          final (saved, entries) = snapshot.data!;
          final goal = saved.goal;
          final today = widget.referenceDay.value;
          final localizations = MaterialLocalizations.of(context);
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    _LatestStatus(goal: goal, today: today),
                    ?widget.extras,
                    if (!widget.readOnly &&
                        !goal.lastRecordableDay(today).isBefore(goal.startsOn))
                      FilledButton(
                        onPressed: _deleting ? null : () => _record(saved),
                        child: const Text('測定値を記録'),
                      ),
                  ],
                );
              }
              final entry = entries[index - 1];
              return ListTile(
                title: Text(
                  localizations.formatFullDate(entry.measurement.day),
                ),
                subtitle: Text(
                  '${formatMeasurement(entry.measurement.value)} ${goal.unit}',
                ),
                onTap: _deleting || widget.readOnly
                    ? null
                    : () => _record(saved, entry),
                trailing: widget.readOnly
                    ? null
                    : IconButton(
                        tooltip: '測定を削除',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: _deleting ? null : () => _delete(entry),
                      ),
              );
            },
          );
        },
      ),
    ),
  );
}

class _LatestStatus extends StatelessWidget {
  const _LatestStatus({required this.goal, required this.today});
  final LatestValueGoal goal;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final progress = goal.progressOn(today);
    final localizations = MaterialLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '基準 ${formatMeasurement(goal.target)} ${goal.unit} ${goal.comparison == ValueComparison.atMost ? '以下' : '以上'}',
        ),
        if (progress.latest case final latest?)
          Text(
            '現在 ${formatMeasurement(latest.value)} ${goal.unit}（${localizations.formatCompactDate(latest.day)}）',
          )
        else
          const Text('未測定'),
        if (progress.firstReachedOn case final date?)
          Text('達成済み ${localizations.formatCompactDate(date)}')
        else if (progress.latest != null)
          const Text('未達成'),
      ],
    );
  }
}

class _MeasurementDialog extends StatefulWidget {
  const _MeasurementDialog({
    required this.saved,
    required this.repository,
    required this.today,
    required this.entry,
    this.onAdditional,
  });
  final VoidCallback? onAdditional;
  final SavedLatestValueGoal saved;
  final LatestValueRepository repository;
  final DateTime Function() today;
  final SavedMeasurement? entry;

  @override
  State<_MeasurementDialog> createState() => _MeasurementDialogState();
}

class _MeasurementDialogState extends State<_MeasurementDialog> {
  late final _value = TextEditingController(
    text: widget.entry == null
        ? null
        : formatMeasurement(widget.entry!.measurement.value),
  );

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DatedEntryDialog(
    goalName: widget.saved.goal.name,
    inSheet: true,
    onAdditional: widget.onAdditional,
    title: widget.entry == null ? '測定値を記録' : '測定値を訂正',
    today: widget.today,
    firstDate: widget.saved.goal.startsOn,
    lastDate: widget.saved.goal.lastRecordableDay,
    initialDate: widget.entry?.measurement.day,
    fields: (saving) => [
      _valueField(_value, '測定値（${widget.saved.goal.unit}）', enabled: !saving),
    ],
    save: (day) => widget.repository.saveMeasurement(
      goalId: widget.saved.id,
      day: day,
      now: widget.today(),
      value: parseMeasurement(_value.text)!,
      measurementId: widget.entry?.id,
    ),
  );
}

Widget _valueField(
  TextEditingController controller,
  String label, {
  bool enabled = true,
}) => TextFormField(
  controller: controller,
  enabled: enabled,
  keyboardType: const TextInputType.numberWithOptions(
    decimal: true,
    signed: true,
  ),
  decoration: InputDecoration(labelText: label),
  validator: (text) => parseMeasurement(text ?? '') == null
      ? '整数部7桁以内、小数点以下2桁以内で入力してください。'
      : null,
);

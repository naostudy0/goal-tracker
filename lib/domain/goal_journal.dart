import 'goal_library.dart';
import 'latest_value_goal.dart';

enum JournalFieldKind {
  number('数値'),
  minutes('時間（分）'),
  check('チェック'),
  text('文章');

  const JournalFieldKind(this.label);
  final String label;

  JournalValue? parse(String input) {
    final value = input.trim();
    if (value.isEmpty) return null;
    return switch (this) {
      number => JournalAmount(
        parseMeasurement(value) ??
            (throw const FormatException('Invalid number.')),
      ),
      minutes => JournalAmount(_parseMinutes(value)),
      check => JournalCheck(switch (value) {
        'true' => true,
        'false' => false,
        _ => throw const FormatException('Invalid check.'),
      }),
      text => JournalText(value),
    };
  }

  static int _parseMinutes(String text) {
    final value = int.tryParse(text);
    if (value == null || !RegExp(r'^[0-9]{1,9}$').hasMatch(text)) {
      throw const FormatException('Invalid minutes.');
    }
    return value;
  }

  bool accepts(JournalValue value) => switch ((this, value)) {
    (number, JournalAmount(:final amount)) =>
      amount >= -maxMeasurement && amount <= maxMeasurement,
    (minutes, JournalAmount(:final amount)) =>
      amount >= 0 && amount <= 999999999,
    (check, JournalCheck()) => true,
    (text, JournalText(text: final content)) => content.trim().isNotEmpty,
    _ => false,
  };
}

sealed class JournalValue {
  const JournalValue();
}

final class JournalAmount extends JournalValue {
  const JournalAmount(this.amount);
  final int amount;
}

final class JournalCheck extends JournalValue {
  const JournalCheck(this.checked);
  final bool checked;
}

final class JournalText extends JournalValue {
  const JournalText(this.text);
  final String text;
}

final class JournalField {
  const JournalField({
    required this.id,
    required this.label,
    required this.kind,
    required this.unit,
    required this.retiredOn,
  });

  final int id;
  final String label;
  final JournalFieldKind kind;
  final String? unit;
  final DateTime? retiredOn;

  String display(JournalValue value) => switch (value) {
    JournalAmount(:final amount) when kind == JournalFieldKind.number =>
      '${formatMeasurement(amount)} ${unit ?? ''}'.trim(),
    JournalAmount(:final amount) => '$amount分',
    JournalCheck(:final checked) => checked ? '実施' : '未実施',
    JournalText(:final text) => text,
  };
}

final class JournalEntry {
  JournalEntry({
    required this.id,
    required this.day,
    required this.note,
    required Map<int, JournalValue> values,
  }) : values = Map.unmodifiable(values);

  final int id;
  final DateTime day;
  final String? note;
  final Map<int, JournalValue> values;
}

typedef Journal = ({List<JournalField> fields, List<JournalEntry> entries});

abstract interface class GoalJournalRepository {
  Future<Journal> load(GoalKey goal);

  /// Loads the configured input fields for each goal without loading its history.
  Future<Map<GoalKey, List<JournalField>>> loadActiveFields();
  Future<void> addField(
    GoalKey goal, {
    required String label,
    required JournalFieldKind kind,
    required String unit,
  });
  Future<void> retireField(GoalKey goal, int fieldId, DateTime today);
  Future<void> save(
    GoalKey goal, {
    required DateTime day,
    required DateTime now,
    required String note,
    required Map<int, JournalValue> values,
    int? entryId,
  });
  Future<void> delete(GoalKey goal, int entryId, DateTime today);
}

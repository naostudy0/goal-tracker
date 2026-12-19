import 'dart:convert';
import 'dart:typed_data';

import '../../domain/cumulative_goal.dart';

/// The interchange format for the single cumulative goal prototype.
final class CumulativeBackupCodec {
  const CumulativeBackupCodec();

  static const maxFileBytes = 1024 * 1024;
  static const _format = 'goal-tracker-cumulative';
  static const _version = 1;
  static final _calendarDate = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  Uint8List encode(CumulativeGoal goal) {
    final bytes = JsonUtf8Encoder().convert({
      'format': _format,
      'formatVersion': _version,
      'goal': {
        'name': goal.name,
        'target': goal.target,
        'startsOn': _writeDate(goal.startsOn),
        'endsOn': switch (goal.endsOn) {
          final day? => _writeDate(day),
          null => null,
        },
        'contributions': [
          for (final entry in goal.contributions)
            {'day': _writeDate(entry.day), 'count': entry.count},
        ],
      },
    });
    if (bytes.length > maxFileBytes) {
      throw const FormatException('Backup exceeds the file size limit.');
    }
    return Uint8List.fromList(bytes);
  }

  CumulativeGoal decode(Uint8List bytes) {
    if (bytes.isEmpty || bytes.length > maxFileBytes) {
      throw const FormatException('Invalid backup size.');
    }
    final document = jsonDecode(utf8.decode(bytes));
    if (document is! Map<String, Object?> ||
        document['format'] != _format ||
        document['formatVersion'] is! int ||
        document['formatVersion'] != _version) {
      throw const FormatException('Unsupported backup format.');
    }
    final goal = document['goal'];
    if (goal is! Map<String, Object?> ||
        goal['name'] is! String ||
        goal['target'] is! int ||
        !goal.containsKey('endsOn') ||
        goal['contributions'] is! List<Object?>) {
      throw const FormatException('Invalid goal in backup.');
    }
    try {
      return CumulativeGoal(
        name: goal['name']! as String,
        target: goal['target']! as int,
        startsOn: _readDate(goal['startsOn']),
        endsOn: switch (goal['endsOn']) {
          final day? => _readDate(day),
          null => null,
        },
        contributions: (goal['contributions']! as List<Object?>).map(_entry),
      );
    } on ArgumentError {
      throw const FormatException('Goal or record is outside its valid range.');
    }
  }

  Contribution _entry(Object? value) {
    if (value is! Map<String, Object?> || value['count'] is! int) {
      throw const FormatException('Invalid contribution in backup.');
    }
    return Contribution(
      day: _readDate(value['day']),
      count: value['count']! as int,
    );
  }

  String _writeDate(DateTime value) => value.toIso8601String().split('T').first;

  DateTime _readDate(Object? value) {
    if (value is! String || !_calendarDate.hasMatch(value)) {
      throw const FormatException('Invalid date in backup.');
    }
    final date = DateTime.tryParse('${value}T00:00:00Z');
    if (date == null || _writeDate(date) != value) {
      throw const FormatException('Invalid date in backup.');
    }
    return date;
  }
}

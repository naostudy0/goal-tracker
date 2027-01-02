import 'dart:convert';
import 'dart:typed_data';

import '../../domain/app_backup.dart';
import '../../domain/cumulative_goal.dart';
import 'backup_json.dart';

/// The interchange format for the single cumulative goal prototype.
final class CumulativeBackupCodec {
  const CumulativeBackupCodec();

  static const _format = 'goal-tracker-cumulative';
  static const _originalVersion = 1;
  static const _revisionVersion = 2;
  static final _calendarDate = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  Future<void> write(CumulativeGoal goal, BackupTextWriter write) async {
    final metadata = jsonEncode(_goalMetadata(goal));
    await write(
      '{"format":"$_format","formatVersion":${_version(goal)},'
      '"goal":${metadata.substring(0, metadata.length - 1)},"contributions":',
    );
    await writeBackupArray(
      Stream.fromIterable(goal.contributions),
      _encodeContribution,
      write,
    );
    if (goal.revisions.length > 1) {
      await write(',"revisions":');
      await writeBackupArray(
        Stream.fromIterable(goal.revisions),
        _encodeRevision,
        write,
      );
    }
    await write('}}');
  }

  Uint8List encode(CumulativeGoal goal) => Uint8List.fromList(
    JsonUtf8Encoder().convert({
      'format': _format,
      'formatVersion': _version(goal),
      'goal': {
        ..._goalMetadata(goal),
        'contributions': goal.contributions.map(_encodeContribution).toList(),
        if (goal.revisions.length > 1)
          'revisions': goal.revisions.map(_encodeRevision).toList(),
      },
    }),
  );

  int _version(CumulativeGoal goal) =>
      goal.revisions.length == 1 ? _originalVersion : _revisionVersion;

  Map<String, Object?> _goalMetadata(CumulativeGoal goal) => {
    'name': goal.name,
    'target': goal.target,
    'startsOn': _writeDate(goal.startsOn),
    'endsOn': goal.endsOn == null ? null : _writeDate(goal.endsOn!),
  };

  Map<String, Object?> _encodeContribution(Contribution entry) => {
    'day': _writeDate(entry.day),
    'count': entry.count,
  };

  Map<String, Object?> _encodeRevision(CumulativeRevision revision) => {
    'effectiveOn': _writeDate(revision.effectiveOn),
    'target': revision.target,
    'endsOn': revision.endsOn == null ? null : _writeDate(revision.endsOn!),
  };

  Future<CumulativeGoal> read(Stream<List<int>> contents) async =>
      _decode(await readBackupJson(contents));

  CumulativeGoal decode(Uint8List bytes) =>
      _decode(jsonDecode(utf8.decode(bytes)));

  CumulativeGoal _decode(Object? document) {
    if (document is! Map<String, Object?> ||
        document['format'] != _format ||
        document['formatVersion'] is! int ||
        !const [
          _originalVersion,
          _revisionVersion,
        ].contains(document['formatVersion'])) {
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
      final revisions = goal['revisions'];
      final hasRevisions = document['formatVersion'] == _revisionVersion;
      if (hasRevisions
          ? revisions is! List<Object?> || revisions.length < 2
          : goal.containsKey('revisions')) {
        throw const FormatException('Invalid revision history in backup.');
      }
      return CumulativeGoal(
        name: goal['name']! as String,
        target: goal['target']! as int,
        startsOn: _readDate(goal['startsOn']),
        endsOn: switch (goal['endsOn']) {
          final day? => _readDate(day),
          null => null,
        },
        contributions: (goal['contributions']! as List<Object?>).map(_entry),
        revisions: hasRevisions
            ? (revisions as List<Object?>).map(_revision)
            : null,
      );
    } on ArgumentError {
      throw const FormatException('Goal or record is outside its valid range.');
    }
  }

  CumulativeRevision _revision(Object? value) {
    if (value is! Map<String, Object?> ||
        value['target'] is! int ||
        !value.containsKey('endsOn')) {
      throw const FormatException('Invalid revision in backup.');
    }
    return CumulativeRevision(
      effectiveOn: _readDate(value['effectiveOn']),
      target: value['target']! as int,
      endsOn: value['endsOn'] == null ? null : _readDate(value['endsOn']),
    );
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

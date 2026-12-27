import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/data/backup/cumulative_backup_codec.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';

void main() {
  const codec = CumulativeBackupCodec();
  final start = DateTime.utc(2027, 1, 1);
  final goal = CumulativeGoal(
    name: 'テスト用の目標',
    target: 100,
    startsOn: start,
    endsOn: DateTime.utc(2027, 1, 10),
    contributions: [
      Contribution(day: start, count: 25),
      Contribution(day: start, count: 0),
    ],
  );

  test('round-trips the goal and all records without derived progress', () {
    final bytes = codec.encode(goal);
    final decoded = codec.decode(bytes);
    expect(decoded.name, goal.name);
    expect(decoded.startsOn, goal.startsOn);
    expect(decoded.endsOn, goal.endsOn);
    expect(decoded.target, goal.target);
    expect(decoded.contributions.map((entry) => entry.count), [25, 0]);
    expect(decoded.progressOn(start)!.remaining, 75);
    expect(codec.encode(decoded), bytes);
    expect(utf8.decode(bytes), isNot(contains('remaining')));
  });

  test('rejects malformed, unsupported, or oversized backups', () {
    final goodJson = utf8.decode(codec.encode(goal));
    for (final invalid in [
      goodJson.replaceFirst('"formatVersion":1', '"formatVersion":2'),
      goodJson.replaceFirst('2027-01-01', '2027-02-30'),
      goodJson.replaceFirst('"count":25', '"count":-25'),
      goodJson.replaceFirst('"count":25', '"count":25.0'),
      goodJson.replaceFirst('"day":"2027-01-01"', '"day":"2027-01-11"'),
      '{',
    ]) {
      expect(
        () => codec.decode(Uint8List.fromList(utf8.encode(invalid))),
        throwsFormatException,
        reason: invalid,
      );
    }
    expect(
      () => codec.decode(Uint8List(CumulativeBackupCodec.maxFileBytes + 1)),
      throwsFormatException,
    );
    expect(
      () => codec.decode(Uint8List.fromList([255])),
      throwsFormatException,
    );
  });

  test(
    'round-trips revised goals and rejects inconsistent version two data',
    () {
      final edited = goal.revise(
        target: 150,
        endsOn: null,
        today: DateTime.utc(2027, 1, 3),
      );
      final bytes = codec.encode(edited);
      final decoded = codec.decode(bytes);
      expect(decoded.revisions.map((version) => version.target), [100, 150]);
      expect(decoded.revisions.last.endsOn, isNull);
      expect(decoded.revisions.last.effectiveOn, DateTime.utc(2027, 1, 3));
      expect(decoded.contributions.map((entry) => entry.count), [25, 0]);
      expect(codec.encode(decoded), bytes);
      final json = utf8.decode(bytes);
      for (final invalid in [
        json.replaceFirst('"target":150', '"target":151'),
        json.replaceFirst(
          '"effectiveOn":"2027-01-03"',
          '"effectiveOn":"2027-01-11"',
        ),
        json.replaceFirst('"formatVersion":2', '"formatVersion":1'),
      ]) {
        expect(
          () => codec.decode(Uint8List.fromList(utf8.encode(invalid))),
          throwsFormatException,
        );
      }
    },
  );
}

import 'calendar_day.dart';

const maxMeasurement = 999999999;

enum ValueComparison {
  atMost,
  atLeast;

  bool matches(int value, int target) => switch (this) {
    atMost => value <= target,
    atLeast => value >= target,
  };
}

/// Values are stored as hundredths so comparisons are exact.
int? parseMeasurement(String input) {
  final match = RegExp(r'^(-?)([0-9]+)(?:\.([0-9]{1,2}))?$')
      .firstMatch(input.trim());
  if (match == null) return null;
  final whole = int.tryParse(match[2]!);
  if (whole == null || whole > maxMeasurement ~/ 100) return null;
  final fraction = int.parse((match[3] ?? '').padRight(2, '0'));
  final value = whole * 100 + fraction;
  if (value > maxMeasurement) return null;
  return match[1] == '-' ? -value : value;
}

String formatMeasurement(int value) {
  final amount = value.abs();
  final fractional = (amount % 100)
      .toString()
      .padLeft(2, '0')
      .replaceFirst(RegExp(r'0+$'), '');
  return '${value < 0 ? '-' : ''}${amount ~/ 100}${fractional.isEmpty ? '' : '.$fractional'}';
}

final class Measurement {
  Measurement({
    required DateTime day,
    required DateTime recordedAt,
    required this.value,
  }) : day = calendarDay(day),
       recordedAt = recordedAt.toUtc() {
    _validateValue(value);
  }

  final DateTime day;
  final DateTime recordedAt;
  final int value;
}

typedef LatestValueProgress = ({Measurement? latest, DateTime? firstReachedOn});

final class LatestValueGoal {
  LatestValueGoal({
    required String name,
    required String unit,
    required this.target,
    required this.comparison,
    required DateTime startsOn,
    DateTime? endsOn,
    Iterable<Measurement> measurements = const [],
  }) : name = name.trim(),
       unit = unit.trim(),
       startsOn = calendarDay(startsOn),
       endsOn = endsOn == null ? null : calendarDay(endsOn),
       measurements = List.unmodifiable(measurements) {
    if (this.name.isEmpty || this.unit.isEmpty) {
      throw ArgumentError('Name and unit are required.');
    }
    _validateValue(target);
    if (this.endsOn case final end? when end.isBefore(this.startsOn)) {
      throw ArgumentError.value(endsOn, 'endsOn');
    }
    if (this.measurements.any((item) => !includes(item.day))) {
      throw ArgumentError('Measurements must fall within the goal period.');
    }
  }

  final String name;
  final String unit;
  final int target;
  final ValueComparison comparison;
  final DateTime startsOn;
  final DateTime? endsOn;

  /// Entries are in ID order, used as the tiebreaker for identical timestamps.
  final List<Measurement> measurements;

  bool includes(DateTime day) {
    final end = endsOn;
    return !day.isBefore(startsOn) && (end == null || !day.isAfter(end));
  }

  DateTime lastRecordableDay(DateTime referenceDate) {
    final today = calendarDay(referenceDate);
    final end = endsOn;
    return end != null && end.isBefore(today) ? end : today;
  }

  LatestValueProgress progressOn(DateTime referenceDate) {
    final day = calendarDay(referenceDate);
    Measurement? latest;
    DateTime? reached;
    for (final item in measurements) {
      if (item.day.isAfter(day)) continue;
      if (latest == null ||
          item.day.isAfter(latest.day) ||
          (item.day == latest.day &&
              !item.recordedAt.isBefore(latest.recordedAt))) {
        latest = item;
      }
      if (comparison.matches(item.value, target) &&
          (reached == null || item.day.isBefore(reached))) {
        reached = item.day;
      }
    }
    return (latest: latest, firstReachedOn: reached);
  }
}

void _validateValue(int value) {
  if (value < -maxMeasurement || value > maxMeasurement) {
    throw ArgumentError.value(value, 'value');
  }
}

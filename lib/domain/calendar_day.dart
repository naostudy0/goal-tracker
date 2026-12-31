/// Represent a calendar date without applying a time-zone conversion.
DateTime calendarDay(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day);

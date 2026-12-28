typedef BackupTextWriter = Future<void> Function(String text);

typedef BackupCounts = ({int goals, int records});

abstract interface class PreparedAppBackup {
  BackupCounts get counts;
}

abstract interface class AppBackupRepository {
  Future<void> export(DateTime now, BackupTextWriter write);
  Future<PreparedAppBackup> inspect(Stream<List<int>> contents);
  Future<bool> canRestoreIntoEmpty();
  Future<bool> restoreIntoEmpty(PreparedAppBackup backup);
}

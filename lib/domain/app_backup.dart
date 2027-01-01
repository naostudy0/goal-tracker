import 'dart:typed_data';

typedef BackupCounts = ({int goals, int records});

abstract interface class PreparedAppBackup {
  BackupCounts get counts;
}

abstract interface class AppBackupRepository {
  Future<Uint8List> export(DateTime now);
  Future<PreparedAppBackup> inspect(Uint8List bytes);
  Future<bool> canRestoreIntoEmpty();
  Future<bool> restoreIntoEmpty(PreparedAppBackup backup);
}

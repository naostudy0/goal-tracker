import 'dart:convert';

import '../../domain/app_backup.dart';

Future<Object?> readBackupJson(Stream<List<int>> contents) =>
    contents.transform(utf8.decoder).transform(json.decoder).single;

Future<void> writeBackupArray<T>(
  Stream<T> rows,
  Object? Function(T) encodeRow,
  BackupTextWriter write,
) async {
  final buffer = StringBuffer('[');
  var separator = '';
  await for (final row in rows) {
    buffer.write(separator);
    buffer.write(jsonEncode(encodeRow(row)));
    separator = ',';
    if (buffer.length >= 64 * 1024) {
      await write(buffer.toString());
      buffer.clear();
    }
  }
  buffer.write(']');
  await write(buffer.toString());
}

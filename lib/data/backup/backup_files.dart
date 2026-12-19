import 'package:flutter/services.dart';

abstract interface class BackupFiles {
  Future<Uint8List?> open({required String mimeType});

  Future<bool> save({
    required String mimeType,
    required String fileName,
    required Uint8List contents,
  });
}

final class AndroidBackupFiles implements BackupFiles {
  const AndroidBackupFiles();

  static const _channel = MethodChannel('goal_tracker/backup_files');

  @override
  Future<Uint8List?> open({required String mimeType}) =>
      _channel.invokeMethod<Uint8List>('read', {'mimeType': mimeType});

  @override
  Future<bool> save({
    required String mimeType,
    required String fileName,
    required Uint8List contents,
  }) async =>
      await _channel.invokeMethod<bool>('write', {
        'mimeType': mimeType,
        'fileName': fileName,
        'contents': contents,
      }) ??
      false;
}

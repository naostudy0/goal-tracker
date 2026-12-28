import 'dart:io';

import 'package:flutter/services.dart';

import '../../domain/app_backup.dart';

abstract interface class BackupFiles {
  Future<T?> open<T>({
    required String mimeType,
    required Future<T> Function(Stream<List<int>>) read,
  });

  Future<bool> save({
    required String mimeType,
    required String fileName,
    required Future<void> Function(BackupTextWriter) write,
  });
}

final class AndroidBackupFiles implements BackupFiles {
  const AndroidBackupFiles();

  static const _channel = MethodChannel('goal_tracker/backup_files');

  @override
  Future<T?> open<T>({
    required String mimeType,
    required Future<T> Function(Stream<List<int>>) read,
  }) => _withTemporaryFile((file) async {
    final selected = await _channel.invokeMethod<bool>('read', {
      'mimeType': mimeType,
      'path': file.path,
    });
    if (selected != true) return null;
    return read(file.openRead());
  });

  @override
  Future<bool> save({
    required String mimeType,
    required String fileName,
    required Future<void> Function(BackupTextWriter) write,
  }) => _withTemporaryFile((file) async {
    final handle = await file.open(mode: FileMode.writeOnly);
    try {
      await write((text) async {
        await handle.writeString(text);
      });
    } finally {
      await handle.close();
    }
    return await _channel.invokeMethod<bool>('write', {
          'mimeType': mimeType,
          'fileName': fileName,
          'path': file.path,
        }) ??
        false;
  });

  Future<T> _withTemporaryFile<T>(Future<T> Function(File) operation) async {
    final path = await _channel.invokeMethod<String>('prepare');
    if (path == null) {
      throw const FileSystemException('Backup storage is unavailable.');
    }
    final file = File(path);
    try {
      return await operation(file);
    } finally {
      await file.delete();
    }
  }
}

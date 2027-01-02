import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/data/backup/backup_files.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('goal_tracker/backup_files');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  test(
    'cleans private transfer files after cancel, failure and successful read',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'backup-transfer-test-',
      );
      addTearDown(() => directory.delete(recursive: true));
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final staged = File.fromUri(directory.uri.resolve('fixture.json'));
      final contents = '[${List.filled(370000, '"架"').join(',')}]';
      var cancel = true;
      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'prepare':
            await staged.create();
            return staged.path;
          case 'read':
            expect(call.arguments['path'], staged.path);
            if (cancel) return null;
            await staged.writeAsString(contents);
            return true;
          case 'write':
            expect(call.arguments['path'], staged.path);
            expect(await staged.length(), greaterThan(1024 * 1024));
            return !cancel;
          default:
            throw MissingPluginException(call.method);
        }
      });

      const files = AndroidBackupFiles();
      expect(
        await files.open(
          mimeType: 'application/json',
          read: (chunks) => chunks.transform(utf8.decoder).join(),
        ),
        isNull,
      );
      expect(await staged.exists(), isFalse);

      expect(
        await files.save(
          mimeType: 'application/json',
          fileName: 'fixture.json',
          write: (write) => write(contents),
        ),
        isFalse,
      );
      expect(await staged.exists(), isFalse);

      cancel = false;
      await expectLater(
        files.save(
          mimeType: 'application/json',
          fileName: 'fixture.json',
          write: (write) async {
            await write('[');
            throw const FileSystemException('synthetic write failure');
          },
        ),
        throwsA(isA<FileSystemException>()),
      );
      expect(await staged.exists(), isFalse);

      final decoded = await files.open(
        mimeType: 'application/json',
        read: (chunks) => chunks.transform(utf8.decoder).join(),
      );
      expect(decoded, contents);
      expect(await staged.exists(), isFalse);
    },
  );
}

import 'dart:typed_data';

import 'package:drift/native.dart' show SqliteException;
import 'package:flutter_test/flutter_test.dart';
import 'package:goal_tracker/app/goal_tracker_app.dart';
import 'package:goal_tracker/data/backup/backup_files.dart';
import 'package:goal_tracker/domain/app_backup.dart';
import 'package:goal_tracker/domain/cumulative_goal.dart';

import 'support/fake_cumulative_goal_repository.dart';
import 'support/fake_daily_habit_repository.dart';
import 'support/fake_goal_library.dart';
import 'support/fake_latest_value_repository.dart';
import 'support/fake_manual_goal_repository.dart';

void main() {
  testWidgets(
    'requires confirmation and refreshes home after all-data restore',
    (tester) async {
      final goals = FakeCumulativeGoalRepository();
      final repository = _BackupRepository(goals);
      final files = _Files();
      await tester.pumpWidget(
        GoalTrackerApp(
          repository: goals,
          habitRepository: FakeDailyHabitRepository(),
          manualRepository: FakeManualGoalRepository(),
          latestRepository: FakeLatestValueRepository(),
          library: FakeGoalLibrary(),
          appBackup: repository,
          backupFiles: files,
          today: () => _day,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('バックアップ'), findsNothing);
      expect(find.text('バックアップ'), findsNothing);
      await tester.tap(find.text('設定'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('累積目標1件のバックアップ'));
      await tester.pumpAndSettle();
      expect(find.text('バックアップを選ぶ'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tester.tap(find.text('すべての目標と記録のバックアップ'));
      await tester.pumpAndSettle();
      expect(find.text('全件バックアップ'), findsOneWidget);

      await tester.tap(find.text('全件を書き出す'));
      await tester.pumpAndSettle();
      expect(files.fileName, 'goal-tracker-all.json');

      for (final (error, message) in [
        (
          const FormatException('Invalid test backup.'),
          'このファイルを復元できません。Goal Trackerの全件バックアップを選んでください。',
        ),
        (
          SqliteException(extendedResultCode: 13, message: 'Test disk full.'),
          '復元できませんでした。端末の空き容量とファイルへのアクセスを確認してください。',
        ),
      ]) {
        repository.inspectError = error;
        await tester.tap(find.text('全件バックアップを選ぶ'));
        await tester.pumpAndSettle();
        expect(find.text(message), findsOneWidget);
        expect(await goals.loadAll(), isEmpty);
      }
      repository.inspectError = null;

      await tester.tap(find.text('全件バックアップを選ぶ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('目標1件と記録1件を復元します。'), findsOneWidget);
      await tester.tap(find.text('キャンセル'));
      await tester.pumpAndSettle();
      expect(await goals.loadAll(), isEmpty);

      await tester.tap(find.text('全件バックアップを選ぶ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('復元する'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ホーム'));
      await tester.pumpAndSettle();
      expect(find.text('残り 3 回'), findsOneWidget);
      await tester.tap(find.text('設定'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('すべての目標と記録のバックアップ'));
      await tester.pumpAndSettle();
      expect(find.text('全件バックアップを選ぶ'), findsNothing);
      expect(find.text('復元は目標と記録が空の環境で利用できます。'), findsOneWidget);
    },
  );
}

final _day = DateTime.utc(2027, 1, 1);

class _BackupRepository implements AppBackupRepository {
  _BackupRepository(this.goals);

  final FakeCumulativeGoalRepository goals;
  Object? inspectError;

  @override
  Future<void> export(DateTime now, BackupTextWriter write) => write('{}');

  @override
  Future<PreparedAppBackup> inspect(Stream<List<int>> contents) async {
    if (inspectError case final error?) throw error;
    return _Backup();
  }

  @override
  Future<bool> canRestoreIntoEmpty() => goals.canRestoreIntoEmpty();

  @override
  Future<bool> restoreIntoEmpty(PreparedAppBackup backup) =>
      goals.restoreIntoEmpty(
        CumulativeGoal(
          name: '架空の目標',
          target: 5,
          startsOn: _day,
          contributions: [Contribution(day: _day, count: 2)],
        ),
      );
}

class _Backup implements PreparedAppBackup {
  @override
  BackupCounts get counts => (goals: 1, records: 1);
}

class _Files implements BackupFiles {
  String? fileName;

  @override
  Future<T?> open<T>({
    required String mimeType,
    required Future<T> Function(Stream<List<int>>) read,
  }) => read(Stream.value(Uint8List(1)));

  @override
  Future<bool> save({
    required String mimeType,
    required String fileName,
    required Future<void> Function(BackupTextWriter) write,
  }) async {
    await write((_) async {});
    this.fileName = fileName;
    return true;
  }
}
